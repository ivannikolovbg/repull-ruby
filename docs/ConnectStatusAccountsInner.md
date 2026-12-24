# Repull::ConnectStatusAccountsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **external_account_id** | **String** | Airbnb: the host id, as a string (it can exceed 2^53). Booking.com: the hotel id. Vrbo: Vrbo&#39;s own account id; &#x60;null&#x60; until it is captured at sign-in. Extranet: the Booking.com account id. PMS: the PMS account id. | [optional] |
| **connection_id** | **String** | Our connection record (&#x60;X-Account-Id&#x60;). Airbnb: the workspace&#39;s Airbnb connection. Vrbo: the workspace&#39;s Vrbo connection, &#x60;null&#x60; when it has none. | [optional] |
| **name** | **String** |  | [optional] |
| **picture_url** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **connected** | **Boolean** | True while the account is active and its authorization is usable. | [optional] |
| **email** | **String** | Vrbo only: the account email. | [optional] |
| **access_type** | [**ConnectionAccessType**](ConnectionAccessType.md) | What this account may do. Airbnb: the tier the host&#39;s token was granted with (&#x60;read_only&#x60;, &#x60;messaging&#x60;, &#x60;full_access&#x60;). Vrbo: &#x60;messaging&#x60; (bookings and messages, no calendar push) or &#x60;full_access&#x60; (also pushes prices and availability). &#x60;null&#x60; when unknown. | [optional] |
| **action** | **Object** | Booking.com: &#x60;{ required, reason: \&quot;needs_mapping\&quot;, message }&#x60; while a room of this hotel is matched to no listing (nothing syncs for that room). Vrbo: set whenever the sign-in is not active — &#x60;reconnecting&#x60; (&#x60;required: false&#x60;: Vrbo signed it out and Repull is signing it back in automatically), &#x60;reconnect_required&#x60; (the host has to sign in again: Vrbo wants a code or a new password, the automatic sign-in kept failing for 30 minutes, or the account was disconnected) or &#x60;sign_in_required&#x60; (a sign-in that was never finished). Expedia: &#x60;reconnecting&#x60;, &#x60;reconnect_required&#x60; or &#x60;sign_in_required&#x60; the same way while the login is not signed in, else &#x60;needs_mapping&#x60; while units are left to map. Null when nothing is needed. | [optional] |
| **fix_url** | **String** | Booking.com: a link that opens room mapping for this hotel (no new Connect session needed). Vrbo: a durable link that opens hosted Connect on this account&#39;s sign-in form. Send the host to it when &#x60;action&#x60; is set; present whenever &#x60;action&#x60; is. | [optional] |
| **notification_received_at** | **Time** | Deprecated: use &#x60;notifications&#x60;. Vrbo only. When Vrbo&#39;s FIRST notification reached &#x60;notificationEmail&#x60;; it stays set even if notifications later stop. &#x60;null&#x60; until then. | [optional] |
| **notifications** | [**VrboNotifications**](VrboNotifications.md) | Vrbo only. Whether Vrbo&#39;s notification emails reach Repull now (&#x60;state&#x60;), when the last one did, and the address to add. When &#x60;state&#x60; is &#x60;missing&#x60;, ask the host to add &#x60;address&#x60; on Vrbo; &#x60;account.notifications_missing&#x60; is sent when that happens. | [optional] |
| **calendar** | [**VrboCalendarAccess**](VrboCalendarAccess.md) | Vrbo only. Whether another tool (such as a PMS) manages this account&#39;s calendar; while &#x60;calendar.managedBy&#x60; is set, calendar sync is off for all its units. | [optional] |
| **notification_email** | **String** | Vrbo only. The address the host can add on Vrbo as a secondary email (with message and reservation notifications on) so new bookings, inquiries and messages arrive within a minute instead of at the scheduled check. Ask every host to add it: notifications are how Vrbo updates reach Repull, the scheduled check is the backup. Hosted Connect shows it on its mapping screen; show it in your own app when you create sessions with &#x60;mapping: \&quot;api\&quot;&#x60;. | [optional] |
| **import** | [**VrboImportStatus**](VrboImportStatus.md) | Vrbo only: where the account import stands. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConnectStatusAccountsInner.new(
  external_account_id: 79730216,
  connection_id: 135,
  name: Casey,
  picture_url: null,
  status: active,
  connected: true,
  email: null,
  access_type: null,
  action: null,
  fix_url: null,
  notification_received_at: null,
  notifications: null,
  calendar: null,
  notification_email: null,
  import: null
)
```

