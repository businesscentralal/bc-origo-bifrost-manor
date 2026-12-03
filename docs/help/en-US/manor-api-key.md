---
title: Store or replace the Manor API key
audience: admin
keywords: API key, masked dialog, clear key
locale: en-us
---

# Store or replace the Manor API key

Use **Set API Key** to store the Manor key for the current Business Central company.

1. In **Manor Setup**, choose **Set API Key**. The dialog is opened from this action, not from search.
2. Enter the new key in **API Key**. The input is masked; the existing stored key is never shown.
3. Choose **OK** to store the new key, replacing the old one. Choose **Cancel** to leave the stored key unchanged.
4. Check **Has API Key** on Manor Setup. This confirms that a key is stored, not that it is valid or has the required permissions.

To remove the stored key, choose **Clear API Key** on Manor Setup. To revoke a compromised key, ask the Manor administrator to revoke it in Manor, then store its replacement here. Clearing it in Business Central does not revoke it in Manor.

Never paste a key into an assistant conversation, request data, a work report, a screenshot or a support log. Ask the administrator for the key through your approved secret-handling process.

Next: [Finish connection setup and check permissions](manor-setup.md).

[Help](index.md) · [Íslenska](../is-IS/manor-api-key.md)
