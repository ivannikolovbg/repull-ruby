# Repull::GetAirbnbListingQuality200ResponseHostMonthlyInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **month** | **Date** | First day of the month the numbers cover. | [optional] |
| **overall_issue_trip_rate** | **String** | Share of the host&#39;s trips that had an issue (reservation issue, low rating or customer-service report) that month. Fraction 0–1 as a decimal string. Always &#x60;null&#x60; when &#x60;source&#x60; is &#x60;listings_aggregate&#x60;: rates cannot be combined across listings without each listing&#39;s trip count, which Airbnb does not return. | [optional] |
| **host_cancellation_rate** | **String** | Share of the host&#39;s reservations the host cancelled that month. Fraction 0–1 as a decimal string. Always &#x60;null&#x60; when &#x60;source&#x60; is &#x60;listings_aggregate&#x60;, for the same reason. | [optional] |
| **cancellations_by_host** | **Integer** | Number of reservations the host cancelled that month. With &#x60;listings_aggregate&#x60;, the sum over the covered listings; &#x60;null&#x60; when none of them has a count that month. | [optional] |
| **trips_cs_report_high_severity** | **Integer** | Number of the host&#39;s trips with a high-severity customer-service report that month. With &#x60;listings_aggregate&#x60;, the sum over the covered listings; &#x60;null&#x60; when none of them has a count that month. | [optional] |
| **listings_covered** | **Integer** | With &#x60;listings_aggregate&#x60;: how many of the host&#39;s listings in your workspace had stats for that month (the basis of the sums). &#x60;null&#x60; when &#x60;source&#x60; is &#x60;airbnb&#x60;. | [optional] |
| **synced_at** | **Time** | When Repull last read this month from Airbnb (with &#x60;listings_aggregate&#x60;, the newest read among the covered listings). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingQuality200ResponseHostMonthlyInner.new(
  month: Sun Nov 01 00:00:00 UTC 2026,
  overall_issue_trip_rate: null,
  host_cancellation_rate: null,
  cancellations_by_host: 1,
  trips_cs_report_high_severity: 0,
  listings_covered: 12,
  synced_at: null
)
```

