using Microsoft.Extensions.Options;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Admin;
using Velomine.Server.Features.Demo;
using Velomine.Server.Features.Notifications.Email;

namespace Velomine.Server.Tests;

/// <summary>When a new account must confirm its email, and the wording of that email, without a server.</summary>
public sealed class SoloTrialTests
{
    [Fact]
    public void EmailVerification_ShouldBeRequired_WhenCloudAndSmtpIsConfigured()
    {
        var cloud = Options.Create(new AccountsOptions { Cloud = true });
        var smtp = Options.Create(new SmtpOptions { Host = "smtp.club.example", From = "velomine@club.example" });
        var off = Options.Create(new DemoOptions());
        Assert.True(EmailVerification.Required(smtp, off, cloud));
        Assert.False(EmailVerification.Required(smtp, off, Options.Create(new AccountsOptions())));
        Assert.False(EmailVerification.Required(Options.Create(new SmtpOptions()), off, cloud));
        Assert.False(EmailVerification.Required(smtp, Options.Create(new DemoOptions { Enabled = true }), cloud));
    }

    [Fact]
    public void EmailVerificationEmail_ShouldUseItsItalianWording_WhenTheMemberSpeaksItalian()
    {
        using var _ = EmailLanguage.Use("it");
        var content = EmailVerificationEmail.Confirmation("https://club.example/verify-email?token=t");

        Assert.Equal("Conferma la tua email per Velomine", content.Subject);
        Assert.Contains("https://club.example/verify-email?token=t", content.Text);
        Assert.Contains("Conferma la mia email", content.Html);
    }
}
