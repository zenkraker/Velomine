using System.Net.Http.Json;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Rides.Watch;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Rides;

public sealed class WatchFolderTests(PostgresFixture postgres) : IDisposable
{
    private readonly string root = Directory.CreateTempSubdirectory("velomine-watch-").FullName;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public void Dispose() => Directory.Delete(root, recursive: true);

    private Task<TestApi> StartAsync(bool cloud = false) =>
        TestApi.StartAsync(postgres, b =>
        {
            b.UseSetting("Velomine:Watch:Path", root);
            b.UseSetting("Velomine:Accounts:Cloud", cloud ? "true" : "false");
        });

    private string FolderOf(TestMember member) => Directory.CreateDirectory(Path.Combine(root, member.Email)).FullName;

    /// <summary>A file is taken at the second look that finds it unchanged.</summary>
    private static async Task LookTwiceAsync(TestApi api)
    {
        var watch = api.Services.GetRequiredService<WatchFolderService>();
        await watch.RunOnceAsync(Ct);
        await watch.RunOnceAsync(Ct);
    }

    private static async Task<RideResponse[]> RidesAsync(HttpClient client)
    {
        for (var i = 0; i < 500; i++)
        {
            var rides = (await client.GetFromJsonAsync<ListRidesResponse>("/api/v1/rides", Ct))!.Rides;
            if (rides.All(r => r.Status != "processing"))
                return [.. (await Task.WhenAll(rides.Select(r => client.GetFromJsonAsync<RideResponse>($"/api/v1/rides/{r.Id}", Ct)))).Select(r => r!)];
            await Task.Delay(20, Ct);
        }

        throw new TimeoutException("A ride was still processing after 10 seconds.");
    }

    [Fact]
    public async Task WatchFolder_ShouldImportTheRideForThatMemberOnly_WhenAFileIsInTheirFolder()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        var other = await api.NewMemberAsync();
        var folder = FolderOf(member);
        await File.WriteAllBytesAsync(Path.Combine(folder, "111.gpx"), Bytes(Gpx(60)), Ct);
        await File.WriteAllTextAsync(Path.Combine(folder, "notes.txt"), "not a ride", Ct);

        await LookTwiceAsync(api);

        var ride = Assert.Single(await RidesAsync(member.Client));
        Assert.Equal("ready", ride.Status);
        Assert.Equal("111.gpx", ride.FileName);
        Assert.Empty(await RidesAsync(other.Client));
        Assert.True(File.Exists(Path.Combine(folder, WatchFolderService.Imported, "111.gpx")));
        Assert.False(File.Exists(Path.Combine(folder, "111.gpx")));
        Assert.True(File.Exists(Path.Combine(folder, "notes.txt")));
    }

    [Fact]
    public async Task WatchFolder_ShouldWait_WhenTheFileIsStillGrowing()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        var path = Path.Combine(FolderOf(member), "111.gpx");
        var content = Bytes(Gpx(60));
        var watch = api.Services.GetRequiredService<WatchFolderService>();

        await File.WriteAllBytesAsync(path, content[..200], Ct);
        await watch.RunOnceAsync(Ct);
        await File.WriteAllBytesAsync(path, content, Ct);
        await watch.RunOnceAsync(Ct);
        Assert.Empty(await RidesAsync(member.Client));

        await watch.RunOnceAsync(Ct);
        Assert.Equal("ready", Assert.Single(await RidesAsync(member.Client)).Status);
    }

    [Fact]
    public async Task WatchFolder_ShouldNotBringTheRideBack_WhenTheMemberDeletedIt()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        await File.WriteAllBytesAsync(Path.Combine(FolderOf(member), "111.gpx"), Bytes(Gpx(60)), Ct);
        await LookTwiceAsync(api);
        var ride = Assert.Single(await RidesAsync(member.Client));

        (await member.Client.DeleteAsync($"/api/v1/rides/{ride.Id}", Ct)).EnsureSuccessStatusCode();
        await LookTwiceAsync(api);

        Assert.Empty(await RidesAsync(member.Client));
    }

    [Fact]
    public async Task WatchFolder_ShouldSetTheFileAsideWithoutARide_WhenItIsARun()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        var folder = FolderOf(member);
        await File.WriteAllBytesAsync(Path.Combine(folder, "run.gpx"), Bytes(Gpx(60, type: "running")), Ct);

        await LookTwiceAsync(api);

        Assert.Empty(await RidesAsync(member.Client));
        Assert.True(File.Exists(Path.Combine(folder, WatchFolderService.Skipped, "run.gpx")));
    }

    [Fact]
    public async Task WatchFolder_ShouldLeaveTheFileAlone_WhenItIsALinkOrTheFolderIsNoMembers()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        var stranger = Directory.CreateDirectory(Path.Combine(root, "nobody@test.local")).FullName;
        var target = Path.Combine(stranger, "111.gpx");
        await File.WriteAllBytesAsync(target, Bytes(Gpx(60)), Ct);
        File.CreateSymbolicLink(Path.Combine(FolderOf(member), "link.gpx"), target);

        await LookTwiceAsync(api);

        Assert.Empty(await RidesAsync(member.Client));
        Assert.True(File.Exists(target));
    }

    [Fact]
    public async Task WatchFolder_ShouldStopTheServerFromStarting_WhenItIsTheCloudService()
    {
        await using var api = await StartAsync(cloud: true);

        Assert.Throws<OptionsValidationException>(() => api.CreateClient());
    }
}
