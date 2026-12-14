# Repull::ReservationActionCapabilitiesWindows

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **can_report_no_show** | [**ReservationActionCapabilitiesWindowsCanReportNoShow**](ReservationActionCapabilitiesWindowsCanReportNoShow.md) |  |  |
| **can_report_invalid_card** | [**ReservationActionCapabilitiesWindowsCanReportNoShow**](ReservationActionCapabilitiesWindowsCanReportNoShow.md) |  |  |
| **can_change_stay** | [**ReservationActionCapabilitiesWindowsCanReportNoShow**](ReservationActionCapabilitiesWindowsCanReportNoShow.md) |  |  |
| **can_report_misconduct** | [**ReservationActionCapabilitiesWindowsCanReportNoShow**](ReservationActionCapabilitiesWindowsCanReportNoShow.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationActionCapabilitiesWindows.new(
  can_report_no_show: null,
  can_report_invalid_card: null,
  can_change_stay: null,
  can_report_misconduct: null
)
```

