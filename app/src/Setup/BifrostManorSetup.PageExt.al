namespace Origo.Bifrost.Manor;

using Origo.Bifrost;

/// <summary>Opens Manor Setup from the Bifröst Related menu, right after Bifrost Setup.</summary>
pageextension 10035635 "Bifrost Manor Setup ori" extends "Bifrost ori"
{
    actions
    {
        addafter(BifrostSetup)
        {
            action(ManorSetup)
            {
                ApplicationArea = All;
                Caption = 'Manor Setup', Comment = 'is-IS=Uppsetning Manor';
                ToolTip = 'Open the Manor setup for this company.', Comment = 'is-IS=Opna uppsetningu Manor fyrir þetta fyrirtæki.';
                Image = Setup;
                RunObject = page "Manor Setup ori";
            }
        }
    }
}
