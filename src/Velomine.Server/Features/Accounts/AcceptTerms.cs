using FastEndpoints;
using FluentValidation;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;
using Velomine.Server.Features.Demo;

namespace Velomine.Server.Features.Accounts;

/// <summary>TermsVersion is the version the member was shown. AllowHealthData true also gives the health data consent.</summary>
public sealed record AcceptTermsRequest(int TermsVersion, bool Accepted, bool AllowHealthData);

public sealed class AcceptTermsValidator : Validator<AcceptTermsRequest>
{
    public AcceptTermsValidator()
    {
        RuleFor(x => x.Accepted).Must(accepted => accepted).WithMessage("Accept the terms to continue.");
        // An app that shows older terms must not record agreement to ones its member never saw.
        RuleFor(x => x.TermsVersion).Equal(LegalConsent.TermsVersion).WithMessage("The terms have changed. Update the app and read them again.");
    }
}

/// <summary>Records that the member accepted the terms shown and, only if they also said yes to it, the health data consent.</summary>
public sealed class AcceptTerms(
    UserManager<User> users, TimeProvider time, IOptions<AccountsOptions> accounts, IOptions<DemoOptions> demo)
    : Endpoint<AcceptTermsRequest, MeResponse>
{
    public override void Configure()
    {
        Post("accounts/me/terms");
        Description(d => d.Accepts<AcceptTermsRequest>("application/json")
            .Produces<MeResponse>(200).ProducesProblem(400).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(AcceptTermsRequest req, CancellationToken ct)
    {
        if (!LegalConsent.Applies(accounts.Value, demo.Value))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var user = (await users.GetUserAsync(User))!;
        user.TermsAcceptedAt = time.GetUtcNow();
        user.TermsVersion = LegalConsent.TermsVersion;
        if (req.AllowHealthData)
        {
            user.HealthConsentAt = time.GetUtcNow();
            user.HealthConsentVersion = LegalConsent.HealthVersion;
        }
        await users.UpdateAsync(user);
        await Send.OkAsync(MeResponse.From(user, await users.GetRolesAsync(user), legal: true), ct);
    }
}
