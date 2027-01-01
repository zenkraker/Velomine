using System.Net.Mail;
using FastEndpoints;
using FluentValidation;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Admin;
using Velomine.Server.Features.Feedback;
using Velomine.Server.Features.Notifications.Email;

namespace Velomine.Server.Features.EarlyAccess;

public sealed class JoinAndroidTestRequest
{
    /// <summary>The address of the member's Google account, which may differ from the one they signed up with.</summary>
    public required string Email { get; set; }
}

public sealed class JoinAndroidTestValidator : Validator<JoinAndroidTestRequest>
{
    public JoinAndroidTestValidator() => RuleFor(x => x.Email).NotEmpty().MaximumLength(200)
        .Must(v => MailAddress.TryCreate(v?.Trim(), out var a) && a.Address == v!.Trim() && a.Host.Contains('.'))
        .WithMessage("Enter a plain email address.");
}

/// <summary>
/// A member offers to test the Android app on Google Play, which invites people by their Google account. Like the
/// site's early-access list, the address is emailed to <c>Velomine:Feedback:Address</c> and stored nowhere: the list
/// is that mailbox. Never log it.
/// </summary>
public sealed class JoinAndroidTest(
    IEmailSender sender,
    IOptions<SmtpOptions> smtp,
    IOptions<FeedbackOptions> feedback,
    ILogger<JoinAndroidTest> logger) : Endpoint<JoinAndroidTestRequest>
{
    public override void Configure()
    {
        Post("early-access/android");
        Options(b => b.RequireRateLimiting(JoinEarlyAccess.RateLimitPolicy));
        Description(d => d.WithName("joinAndroidTest").Accepts<JoinAndroidTestRequest>("application/json")
            .Produces(204).ProducesProblem(400).Produces(401).Produces(429).Produces(503), clearDefaults: true);
    }

    public override async Task HandleAsync(JoinAndroidTestRequest req, CancellationToken ct)
    {
        if (feedback.Value.Configured && smtp.Value.Configured)
        {
            var mail = new OutgoingEmail(
                feedback.Value.Address!.Trim(),
                "Velomine Android tester",
                $"Google account\n{req.Email.Trim()}\n\nLeft in the app, to be invited to the test on Google Play.\n");
            try
            {
                var result = await sender.SendAsync([mail], ct);
                if (result.Failure is null && result.Results[0].Outcome == EmailOutcome.Sent)
                {
                    await Send.NoContentAsync(ct);
                    return;
                }

                logger.LogWarning("Could not send an Android tester email ({Exception}).", result.Failure?.GetType().Name ?? "refused");
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                logger.LogWarning("Could not send an Android tester email ({Exception}).", ex.GetType().Name);
            }
        }

        await Send.StatusCodeAsync(503, ct);
    }
}
