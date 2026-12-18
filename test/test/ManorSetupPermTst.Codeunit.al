namespace Origo.Bifrost.Manor.Test;

using Origo.Bifrost;
using Origo.Bifrost.Manor;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>Issue #28 AC2: the Manor Setup action on the Bifröst page per permission set (Full, Read, no setup access) in both languages.</summary>
codeunit 98291 "Manor Setup Perm Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;
    TestHttpRequestPolicy = BlockOutboundRequests;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        PermissionsMock: Codeunit "Permissions Mock";
        BaseSetTok: Label 'BIFROST LicAdm ori', Locked = true;
        FullSetTok: Label 'BIFROST MnrFull ori', Locked = true;
        ReadSetTok: Label 'BIFROST MnrRead ori', Locked = true;
        TestSetTok: Label 'Manor Setup Test ori', Locked = true;

    /// <summary>Full role, English: the action is shown and opens Manor Setup.</summary>
    [Test]
    procedure Scenario_AC2_FullEnglish()
    begin
        VerifyCell(FullSetTok, 1033, 'Manor Setup');
    end;

    /// <summary>Full role, Icelandic: the action is shown and opens Manor Setup.</summary>
    [Test]
    procedure Scenario_AC2_FullIcelandic()
    begin
        VerifyCell(FullSetTok, 1039, 'Uppsetning Manor');
    end;

    /// <summary>Read role, English: the action is shown and opens Manor Setup.</summary>
    [Test]
    procedure Scenario_AC2_ReadEnglish()
    begin
        VerifyCell(ReadSetTok, 1033, 'Manor Setup');
    end;

    /// <summary>Read role, Icelandic: the action is shown and opens Manor Setup.</summary>
    [Test]
    procedure Scenario_AC2_ReadIcelandic()
    begin
        VerifyCell(ReadSetTok, 1039, 'Uppsetning Manor');
    end;

    /// <summary>No Manor role, English: the setup page does not open.</summary>
    [Test]
    procedure Scenario_AC2_NoSetupAccessEnglish()
    begin
        VerifyNoAccessCell(1033);
    end;

    /// <summary>No Manor role, Icelandic: the setup page does not open.</summary>
    [Test]
    procedure Scenario_AC2_NoSetupAccessIcelandic()
    begin
        VerifyNoAccessCell(1039);
    end;

    local procedure VerifyCell(ManorSet: Code[20]; LanguageId: Integer; ExpectedCaption: Text)
    var
        BifrostPage: TestPage "Bifrost ori";
        SetupPage: TestPage "Manor Setup ori";
        SavedLanguage: Integer;
    begin
        // [GIVEN] Existing setup, restrictive permissions with the Bifröst page base set plus one Manor role.
        Initialize();
        LowerPermissions.SetExactPermissionSet(TestSetTok);
        LowerPermissions.AddPermissionSet(BaseSetTok);
        LowerPermissions.AddPermissionSet(ManorSet);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        // [WHEN] The user opens the Bifröst page and invokes the setup action.
        BifrostPage.OpenView();
        Assert.IsTrue(BifrostPage.ManorSetup.Visible(), 'The Manor setup action must be visible for ' + ManorSet);
        Assert.IsTrue(BifrostPage.ManorSetup.Enabled(), 'The Manor setup action must be enabled for ' + ManorSet);
        SetupPage.Trap();
        BifrostPage.ManorSetup.Invoke();
        // [THEN] The same setup page opens in the user language.
        Assert.AreEqual(ExpectedCaption, SetupPage.Caption(), 'The action must open Manor Setup for ' + ManorSet);
        SetupPage.Close();
        BifrostPage.Close();
        GlobalLanguage(SavedLanguage);
    end;

    local procedure VerifyNoAccessCell(LanguageId: Integer)
    var
        BifrostPage: TestPage "Bifrost ori";
        SavedLanguage: Integer;
    begin
        // [GIVEN] Existing setup, restrictive permissions with the Bifröst page base set and no Manor role.
        Initialize();
        LowerPermissions.SetExactPermissionSet(TestSetTok);
        LowerPermissions.AddPermissionSet(BaseSetTok);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        // [WHEN] The user opens the Bifröst page.
        BifrostPage.OpenView();
        // [THEN] The setup page cannot be opened: the action is hidden or disabled, or invoking it fails.
        if BifrostPage.ManorSetup.Visible() and BifrostPage.ManorSetup.Enabled() then
            asserterror BifrostPage.ManorSetup.Invoke();
        BifrostPage.Close();
        GlobalLanguage(SavedLanguage);
    end;

    local procedure Initialize()
    var
        Setup: Record "Manor Setup ori";
    begin
        Assert.IsTrue(PermissionsMock.IsStarted(), 'The runner must enable restrictive permission mocking.');
        Setup.GetRecordOnce();
        Commit();
    end;
}
