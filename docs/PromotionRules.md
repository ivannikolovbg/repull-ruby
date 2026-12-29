# Repull::PromotionRules

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **campaign** | **String** | Booking.com campaigns: &#x60;black_friday&#x60;, &#x60;getaway&#x60;, &#x60;late_escape&#x60;, &#x60;early_year&#x60;. | [optional] |
| **audience** | **String** | &#x60;public&#x60;, &#x60;subscribers&#x60; (members only, at least 10%; on Expedia a &#x60;deal&#x60; with it is the member-only deal), &#x60;app&#x60;, &#x60;all&#x60; (app and mobile web), &#x60;packages&#x60; (Expedia: travellers booking the stay in a package with a flight or car), or a country id from the catalog (e.g. &#x60;united_kingdom_pos&#x60;). | [optional] |
| **stay_window** | [**PromotionRulesStayWindow**](PromotionRulesStayWindow.md) |  | [optional] |
| **booking_window** | [**PromotionRulesBookingWindow**](PromotionRulesBookingWindow.md) |  | [optional] |
| **last_minute** | [**PromotionRulesLastMinute**](PromotionRulesLastMinute.md) |  | [optional] |
| **early_booker_days** | **Integer** | Bookings made at least this many days before arrival. Expedia: 31–500 (1–30 is a &#x60;last_minute&#x60; deal). | [optional] |
| **min_nights** | **Integer** | Minimum nights. Expedia: 1–28. | [optional] |
| **max_nights** | **Integer** | Expedia only: maximum nights (1–28). Absent when the promotion has no maximum. | [optional] |
| **member_tiers** | [**PromotionRulesMemberTiers**](PromotionRulesMemberTiers.md) |  | [optional] |
| **non_refundable** | **Boolean** |  | [optional] |
| **blackout_dates** | **Array&lt;Date&gt;** | Airbnb top-rated guests and mobile-only discounts, as read (prefer the promotion’s top-level &#x60;blackoutDates&#x60;). Not taken on create — set them with &#x60;PATCH&#x60; and &#x60;blackoutDates: { add, remove }&#x60;. | [optional] |
| **blackout_dates_quota** | [**PromotionRulesBlackoutDatesQuota**](PromotionRulesBlackoutDatesQuota.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionRules.new(
  campaign: null,
  audience: null,
  stay_window: null,
  booking_window: null,
  last_minute: null,
  early_booker_days: null,
  min_nights: null,
  max_nights: null,
  member_tiers: null,
  non_refundable: null,
  blackout_dates: null,
  blackout_dates_quota: null
)
```

