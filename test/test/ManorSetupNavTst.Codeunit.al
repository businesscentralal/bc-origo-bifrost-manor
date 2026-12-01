namespace Origo.Bifrost.Manor.Test;

using Origo.Bifrost;
using Origo.Bifrost.Manor;
using System.TestLibraries.Utilities;

/// <summary>Issue #19: the Bifröst page Related action opens Manor Setup in both languages.</summary>
codeunit 98290 "Manor Setup Nav Tst ori"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = BlockOutboundRequests;

    var
        Assert: Codeunit "Library Assert";

    /// <summary>Opens existing setup through the English action without changing settings.</summary>
    [Test]
    procedure Scenario_AC01_EnglishActionOpensExistingSetup()
    begin
        VerifyExistingSetup(1033, 'Manor Setup');
    end;

    /// <summary>Opens existing setup through the Icelandic action without changing settings.</summary>
    [Test]
    procedure Scenario_AC01_IcelandicActionOpensExistingSetup()
    begin
        VerifyExistingSetup(1039, 'Uppsetning Manor');
    end;

    /// <summary>Uses the normal setup page initialization when setup is missing.</summary>
    [Test]
    procedure Scenario_AC01_MissingSetupIsCreatedBySetupPage()
    var
        Setup: Record "Manor Setup ori";
        BifrostPage: TestPage "Bifrost ori";
        SetupPage: TestPage "Manor Setup ori";
    begin
        // [GIVEN] The company has no Manor setup yet.
        Setup.DeleteAll(true);
        BifrostPage.OpenView();
        SetupPage.Trap();
        // [WHEN] The Related action is invoked.
        BifrostPage.ManorSetup.Invoke();
        // [THEN] The normal setup page opens and initializes its singleton.
        Assert.IsTrue(SetupPage.Environment.Visible(), 'The Manor setup page must open');
        SetupPage.Enabled.AssertEquals(false);
        SetupPage.Close();
        BifrostPage.Close();
        Assert.IsTrue(Setup.Get(), 'The setup page must initialize missing setup');
        Assert.RecordCount(Setup, 1);
        Setup.DeleteAll(true);
    end;

    local procedure VerifyExistingSetup(LanguageId: Integer; ExpectedCaption: Text)
    var
        Setup: Record "Manor Setup ori";
        BifrostPage: TestPage "Bifrost ori";
        SetupPage: TestPage "Manor Setup ori";
        SavedLanguage: Integer;
    begin
        // [GIVEN] Existing (default, disabled) setup and the requested user language.
        Setup.DeleteAll(true);
        Setup.GetRecordOnce();
        Assert.IsFalse(Setup.Enabled, 'New setup must start disabled');
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        BifrostPage.OpenView();
        Assert.IsTrue(BifrostPage.ManorSetup.Visible(), 'The Manor setup entry must be visible');
        SetupPage.Trap();
        // [WHEN] The action is invoked from the Bifröst page.
        BifrostPage.ManorSetup.Invoke();
        // [THEN] The existing setup opens in the user language without changing the company switch.
        Assert.AreEqual(ExpectedCaption, SetupPage.Caption(), 'The setup page must open in the user language');
        SetupPage.Enabled.AssertEquals(false);
        SetupPage.Close();
        BifrostPage.Close();
        GlobalLanguage(SavedLanguage);
        Setup.Get();
        Assert.IsFalse(Setup.Enabled, 'Opening setup must preserve existing settings');
        Setup.DeleteAll(true);
    end;
}
