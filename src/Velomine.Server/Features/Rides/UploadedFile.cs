namespace Velomine.Server.Features.Rides;

/// <summary>The one file of a multipart upload, for the endpoints that take a file.</summary>
public static class UploadedFile
{
    /// <summary>
    /// The request's only file, or null when it sent none, more than one, an empty one, or a body that is not a
    /// readable multipart form (no boundary, a malformed part): the caller answers 400, not the 500 reading it would throw.
    /// </summary>
    public static async Task<IFormFile?> OneAsync(HttpContext context, CancellationToken ct)
    {
        if (!context.Request.HasFormContentType) return null;
        IFormCollection form;
        try
        {
            form = await context.Request.ReadFormAsync(ct);
        }
        catch (InvalidDataException)
        {
            return null;
        }

        return form.Files is [{ Length: > 0 } file] ? file : null;
    }
}
