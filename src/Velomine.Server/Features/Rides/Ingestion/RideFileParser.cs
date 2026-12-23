using System.IO.Compression;

namespace Velomine.Server.Features.Rides.Ingestion;

/// <summary>Turns an uploaded file into rides. The format is recognised from the content, not from the file name.</summary>
public static class RideFileParser
{
    /// <summary>Largest file after unzipping, so a small .gz cannot expand without limit.</summary>
    private const int MaxBytes = 200 * 1024 * 1024;

    /// <summary>How much of a file, once unzipped, is looked at to recognise it.</summary>
    private const int HeadBytes = 64 * 1024;

    public const string UnsupportedFormat = "unsupported_format";
    public const string UnsupportedFormatMessage = "Only FIT, GPX and TCX files are supported.";

    /// <summary>
    /// Whether the content starts as a FIT, GPX or TCX file, gzipped or not. A damaged file of a supported format still
    /// passes: it is kept, and <see cref="Parse"/> says what is wrong with it.
    /// </summary>
    public static bool IsSupported(Stream file)
    {
        Span<byte> magic = stackalloc byte[3];
        var isGzip = file.ReadAtLeast(magic, magic.Length, throwOnEndOfStream: false) == magic.Length && IsGzip(magic);
        file.Position = 0;

        var head = new byte[HeadBytes];
        int length;
        try
        {
            using var content = isGzip ? new GZipStream(file, CompressionMode.Decompress, leaveOpen: true) : file;
            length = content.ReadAtLeast(head, head.Length, throwOnEndOfStream: false);
        }
        catch (InvalidDataException)
        {
            return false;
        }

        return IsFit(head.AsSpan(0, length)) || XmlRideFiles.RootName(head, length) is Gpx or Tcx;
    }

    public static IReadOnlyList<ParsedRide> Parse(byte[] file)
    {
        var data = IsGzip(file) ? Unzip(file) : file;

        if (IsFit(data))
            return FitParser.Parse(data);

        var document = XmlRideFiles.Load(data);
        return document.Root?.Name.LocalName switch
        {
            Gpx => GpxParser.Parse(document),
            Tcx => TcxParser.Parse(document),
            _ => throw new RideParseException(UnsupportedFormat, UnsupportedFormatMessage),
        };
    }

    /// <summary>The root elements of the two XML formats.</summary>
    private const string Gpx = "gpx";
    private const string Tcx = "TrainingCenterDatabase";

    private static bool IsFit(ReadOnlySpan<byte> data) => data.Length >= 12 && data[8..12].SequenceEqual(".FIT"u8);

    private static bool IsGzip(ReadOnlySpan<byte> data) => data.Length > 2 && data[0] == 0x1f && data[1] == 0x8b;

    private static byte[] Unzip(byte[] compressed)
    {
        try
        {
            using var gzip = new GZipStream(new MemoryStream(compressed), CompressionMode.Decompress);
            using var output = new MemoryStream();
            var buffer = new byte[81920];
            int read;
            while ((read = gzip.Read(buffer)) > 0)
            {
                output.Write(buffer, 0, read);
                if (output.Length > MaxBytes) throw new RideParseException("file_too_large", "The file is too large once unzipped.");
            }

            return output.ToArray();
        }
        catch (InvalidDataException)
        {
            throw new RideParseException("corrupt_file", "The gzip file is damaged.");
        }
    }
}
