# Repull::GetAirbnbListingQuality200ResponseHostMonthlyInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **month** | **Date** | First day of the month the numbers cover. | [optional] |
| **overall_issue_trip_rate** | **String** | Share of the host&#39;s trips that had an issue (reservation issue, low rating or customer-service report) that month. Fraction 0–1 as a decimal string. | [optional] |
| **host_cancellation_rate** | **String** | Share of the host&#39;s reservations the host cancelled that month. Fraction 0–1 as a decimal string. | [optional] |
| **cancellations_by_host** | **Integer** | Number of reservations the host cancelled that month. | [optional] |
| **trips_cs_report_high_severity** | **Integer** | Number of the host&#39;s trips with a high-severity customer-service report that month. | [optional] |
| **synced_at** | **Time** | When Repull last read this month from Airbnb. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingQuality200ResponseHostMonthlyInner.new(
  month: Sun Nov 01 00:00:00 UTC 2026,
  overall_issue_trip_rate: 0.0500,
  host_cancellation_rate: 0.0000,
  cancellations_by_host: 0,
  trips_cs_report_high_severity: 0,
  synced_at: null
)
```

