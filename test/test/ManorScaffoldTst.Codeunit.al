namespace Origo.Bifrost.Manor.Test;

using Origo.Bifrost;
using Origo.Bifrost.Manor;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>
/// Asserts that Bifrost Manor makes itself known to Bifrost Foundation's
/// application registry. Foundation shows the setup notifications for the whole family on its
/// own Bifrost Setup page, and it can only report on an application that answers
/// <c>OnRegisterApps</c> - so losing the subscriber would silently drop this app off that page.
/// </summary>
codeunit 98200 "Manor Scaffold Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        PermissionsMock: Codeunit "Permissions Mock";
        AppUnderTestId: Guid;
        AppNameTok: Label 'Bifrost Manor', Locked = true;
        AppIdNotFoundErr: Label 'The test app must depend on %1 for this test to resolve its app id.', Comment = '%1 = the app name', Locked = true;

    /// <summary>Checks the installed app registration through Foundation discovery.</summary>
    [Test]
    procedure Scenario_AC01_AppIsRegistered()
    var
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
    begin
        // [GIVEN] The module id of the app under test
        Initialize();

        // [WHEN] Foundation builds the registry of installed Bifrost applications
        AppRegistry.GetApps(TempApps);

        // [THEN] Bifrost Manor is in it, under its own module id and name
        Assert.IsTrue(TempApps.Get(AppUnderTestId), 'Bifrost Manor should register itself with the Bifrost application registry.');
        Assert.AreEqual(AppNameTok, TempApps."App Name", 'The registry should carry the app display name.');
        Assert.AreEqual(Page::"Manor Setup ori", TempApps."Setup Page Id", 'The registry must link to Manor Setup.');
    end;

    /// <summary>Rebuilding the registry retains exactly one entry for this app.</summary>
    [Test]
    procedure Scenario_AC01_RebuildHasNoDuplicates()
    var
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
    begin
        // [GIVEN] A populated registry with this app installed.
        Initialize();
        AppRegistry.GetApps(TempApps);

        // [WHEN] Discovery is refreshed for the same installed apps.
        AppRegistry.GetApps(TempApps);

        // [THEN] There is exactly one row for this app, without a fictitious setup page.
        TempApps.SetRange("App Id", AppUnderTestId);
        Assert.AreEqual(1, TempApps.Count(), 'Repeated discovery must not duplicate the application.');
        TempApps.FindFirst();
        Assert.AreEqual(Page::"Manor Setup ori", TempApps."Setup Page Id", 'The registry must retain the setup page.');
    end;

    /// <summary>Checks Manor's own HTTP requirement through registry discovery in English.</summary>
    [Test]
    procedure Issue30_AC02_HttpRequiredEnglish()
    begin
        VerifyHttpRequired(1033);
    end;

    /// <summary>Checks Manor's own HTTP requirement through registry discovery in Icelandic.</summary>
    [Test]
    procedure Issue30_AC02_HttpRequiredIcelandic()
    begin
        VerifyHttpRequired(1039);
    end;

    local procedure VerifyHttpRequired(LanguageId: Integer)
    var
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
        PreviousLanguage: Integer;
        IsRegistered: Boolean;
        HttpRequired: Boolean;
        RegistrationCount: Integer;
    begin
        // [GIVEN] Manor is installed and registry discovery runs in the requested language.
        Initialize();
        Assert.IsTrue(PermissionsMock.IsStarted(), 'The test runner must enable permission mocking.');
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
        LowerPermissions.AddPermissionSet('Manor Setup Test ori');

        // [WHEN] Foundation discovers and rebuilds its temporary application registry.
        AppRegistry.GetApps(TempApps);
        AppRegistry.GetApps(TempApps);
        IsRegistered := TempApps.Get(AppUnderTestId);
        HttpRequired := TempApps."Http Required";
        TempApps.SetRange("App Id", AppUnderTestId);
        RegistrationCount := TempApps.Count();
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(PreviousLanguage);

        // [THEN] The single Manor registration requires its own outbound HTTP permission.
        Assert.IsTrue(IsRegistered, 'Manor must be registered in each supported language.');
        Assert.IsTrue(HttpRequired, 'Manor owns its production HttpClient and must require HTTP permission.');
        Assert.AreEqual(1, RegistrationCount, 'Rebuilding discovery must retain exactly one Manor registration.');
    end;

    /// <summary>Exercises licence-administrator setup access in English.</summary>
    [Test]
    procedure Scenario_AC05_LicenceAdmin_OpensReadOnlySetupEnglish()
    begin
        // [SCENARIO] Scaffold: registration preserves the licence-administrator boundary.
        VerifySetupAccess(1033);
    end;

    /// <summary>Exercises licence-administrator setup access in Icelandic.</summary>
    [Test]
    procedure Scenario_AC05_LicenceAdmin_OpensReadOnlySetupIcelandic()
    begin
        // [SCENARIO] Scaffold: registration preserves the licence-administrator boundary.
        VerifySetupAccess(1039);
    end;

    local procedure VerifySetupAccess(LanguageId: Integer)
    var
        BifrostSetup: Record "Setup ori";
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
        SetupPage: TestPage "Setup ori";
        TestAppInfo: ModuleInfo;
        Dependency: ModuleDependencyInfo;
        AppId: Guid;
        PreviousLanguage: Integer;
        IsEditable: Boolean;
        CanWriteSetup: Boolean;
        IsRegistered: Boolean;
    begin
        // [GIVEN] An installed app and an initialized setup, with permission mocking active.
        Assert.IsTrue(PermissionsMock.IsStarted(), 'The test runner must enable permission mocking.');
        NavApp.GetCurrentModuleInfo(TestAppInfo);
        foreach Dependency in TestAppInfo.Dependencies() do
            if Dependency.Name() = 'Bifrost Manor' then
                AppId := Dependency.Id();
        Assert.IsFalse(IsNullGuid(AppId), 'The test app must depend on Bifrost Manor.');
        BifrostSetup.InsertIfNotExists();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
        LowerPermissions.AddPermissionSet('Manor Setup Test ori');

        // [WHEN] The real page invokes registration, before any direct registry warm-up.
        SetupPage.OpenView();
        IsEditable := SetupPage.Editable();
        CanWriteSetup := BifrostSetup.WritePermission();
        SetupPage.Close();
        AppRegistry.GetApps(TempApps);
        IsRegistered := TempApps.Get(AppId);
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(PreviousLanguage);

        // [THEN] Registration succeeds while the administrator boundary remains intact.
        Assert.IsTrue(IsRegistered, 'Bifrost Manor must be registered for the licence administrator.');
        Assert.IsFalse(IsEditable, 'A licence administrator must not edit Bifrost Setup.');
        Assert.IsFalse(CanWriteSetup, 'Opening setup must not grant direct setup-write permission.');
    end;

    /// <summary>
    /// Resolves the module id of Bifrost Manor from this test app's own dependency
    /// list, so the test never carries a hard-coded guid.
    /// </summary>
    local procedure Initialize()
    var
        TestAppInfo: ModuleInfo;
        Dependency: ModuleDependencyInfo;
    begin
        Clear(AppUnderTestId);
        NavApp.GetCurrentModuleInfo(TestAppInfo);
        foreach Dependency in TestAppInfo.Dependencies() do
            if Dependency.Name() = AppNameTok then
                AppUnderTestId := Dependency.Id();

        if IsNullGuid(AppUnderTestId) then
            Error(AppIdNotFoundErr, AppNameTok);
    end;
}
