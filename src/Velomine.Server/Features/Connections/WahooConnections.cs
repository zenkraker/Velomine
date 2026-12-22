using System.Security.Cryptography;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Connections;

/// <summary>The one place that reads and writes a connection's tokens. They are encrypted in the database and never logged.</summary>
public sealed class WahooConnections(
    VelomineDbContext db,
    WahooClient wahoo,
    IDataProtectionProvider protection,
    TimeProvider time,
    ILogger<WahooConnections> logger)
{
    private readonly IDataProtector protector = protection.CreateProtector("velomine.connection-tokens");

    /// <summary>Puts new tokens on the connection. The caller saves.</summary>
    public void SetTokens(ServiceConnection connection, WahooTokens tokens)
    {
        connection.AccessToken = protector.Protect(tokens.AccessToken);
        connection.RefreshToken = protector.Protect(tokens.RefreshToken);
        connection.AccessTokenExpiresAt = time.GetUtcNow().AddSeconds(tokens.ExpiresIn);
    }

    /// <summary>
    /// A token that works for the next few minutes, renewed when needed. A renewed pair is saved before it is used:
    /// Wahoo ends the old pair at the first call with the new one.
    /// </summary>
    public async Task<string> AccessTokenAsync(ServiceConnection connection, CancellationToken ct)
    {
        try
        {
            if (connection.AccessTokenExpiresAt > time.GetUtcNow().AddMinutes(5)) return protector.Unprotect(connection.AccessToken);
            var tokens = await wahoo.RefreshAsync(protector.Unprotect(connection.RefreshToken), ct);
            SetTokens(connection, tokens);
            await db.SaveChangesAsync(ct);
            return tokens.AccessToken;
        }
        catch (CryptographicException)
        {
            // The server's keys were replaced, so what is stored can no longer be read.
            throw new WahooRefusedException();
        }
    }

    /// <summary>
    /// Withdraws the approval at Wahoo. Best effort: a Wahoo that is down or already forgot the rider must not keep
    /// them from disconnecting here, or from deleting their account.
    /// </summary>
    public async Task RevokeAsync(Guid userId, CancellationToken ct)
    {
        if (await db.ServiceConnections.FirstOrDefaultAsync(c => c.UserId == userId && c.Service == ConnectionServices.Wahoo, ct)
            is not { } connection) return;
        try
        {
            await wahoo.RevokeAsync(await AccessTokenAsync(connection, ct), ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or WahooRefusedException or System.Text.Json.JsonException or DbUpdateException
            || (ex is TaskCanceledException && !ct.IsCancellationRequested))
        {
            logger.LogWarning("Could not withdraw an approval at Wahoo ({Exception}).", ex.GetType().Name);
        }
    }
}
