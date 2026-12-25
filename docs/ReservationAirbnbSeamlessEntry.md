# Repull::ReservationAirbnbSeamlessEntry

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;pending&#x60;: nothing sent yet (the lock has not assigned the code). &#x60;sent&#x60;: Airbnb has the access window and shows the guest their code. &#x60;failed&#x60;: the last send failed; Repull retries. &#x60;ended&#x60;: the access window was closed (cancellation or code removed). |  |
| **access_start** | **Time** | When the guest&#39;s code starts working. |  |
| **access_end** | **Time** | When the guest&#39;s code stops working. |  |
| **backup_activated** | **Boolean** | &#x60;true&#x60; when Airbnb asked for the stay&#39;s backup code (the guest&#39;s code did not work) and Repull gave it. |  |
| **pushed_at** | **Time** | When Repull last sent the stay to Airbnb. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationAirbnbSeamlessEntry.new(
  status: null,
  access_start: null,
  access_end: null,
  backup_activated: null,
  pushed_at: null
)
```

