# Repull::AccountCalendarAccessChangedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **workspace_id** | **Integer** |  |  |
| **provider** | **String** |  |  |
| **account_id** | **String** | Vrbo&#39;s account number (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/vrbo-login&#x60;). Expedia: the account id in the connection handle &#x60;expedia:&lt;accountId&gt;&#x60;. |  |
| **connection_id** | **Integer** | The workspace&#39;s Vrbo connection record. |  |
| **calendar** | [**VrboCalendarAccess**](VrboCalendarAccess.md) |  |  |
| **changed_at** | **Time** |  |  |
| **properties** | [**Array&lt;AccountCalendarAccessChangedPayloadPropertiesInner&gt;**](AccountCalendarAccessChangedPayloadPropertiesInner.md) | Expedia only: each property whose own state changed, with that state. Expedia reports it per property, so &#x60;calendar&#x60; is the account&#39;s summary (managed while at least one property is) and this says which properties changed. Absent for Vrbo. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountCalendarAccessChangedPayload.new(
  workspace_id: null,
  provider: null,
  account_id: null,
  connection_id: null,
  calendar: null,
  changed_at: null,
  properties: null
)
```

