namespace Origo.Bifrost.Manor;

using Origo.Bifrost;

/// <summary>
/// Registers Bifrost Manor with Foundation for application discovery and setup notifications.
/// Only temporary application metadata is added; Foundation owns all setup notifications.
/// </summary>
codeunit 10035635 "Manor Registration ori"
{
    Access = Internal;
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"App Registry ori", OnRegisterApps, '', false, false)]
    local procedure RegisterApp(var Apps: Record "Registered App ori" temporary)
    var
        AppRegistry: Codeunit "App Registry ori";
        AppInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(AppInfo);
        // HttpClient in app/src/Transport/ManorHTTPImpl.Codeunit.al requires this app's HTTP permission.
        AppRegistry.AddApp(Apps, AppInfo.Id(), CopyStr(AppInfo.Name(), 1, 250), Page::"Manor Setup ori", true);
    end;
}
