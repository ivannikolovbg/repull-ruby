# Repull::GuestReputation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **verified** | **Boolean** | Airbnb only: Airbnb&#39;s &#x60;is_guest_verified&#x60;; &#x60;null&#x60; when Airbnb did not say. | [optional] |
| **review_score** | **Float** | Airbnb only: average of the category ratings (1–5). &#x60;null&#x60; when the guest has no ratings. | [optional] |
| **review_count** | **Integer** | Airbnb only: reviews the guest received as the primary booker. &#x60;0&#x60; when Airbnb reports none. | [optional] |
| **category_ratings** | [**Array&lt;GuestReputationCategoryRatingsInner&gt;**](GuestReputationCategoryRatingsInner.md) | Airbnb only. | [optional] |
| **email_verified** | **Boolean** | Booking.com only: the guest verified their email address with Booking.com. | [optional] |
| **phone_verified** | **Boolean** | Booking.com only: the guest verified their phone number with Booking.com. | [optional] |
| **completed_stays** | **String** | Booking.com only: completed stays on Booking.com, as Booking.com states it. &#x60;\&quot;5+\&quot;&#x60; means at least five; &#x60;null&#x60; when Booking.com gives no count. | [optional] |
| **has_no_show** | **Boolean** | Booking.com only: the guest has a no-show on record. | [optional] |
| **has_past_misconduct** | **Boolean** | Booking.com only: the guest has past misconduct on record. | [optional] |
| **domestic** | **Boolean** | Booking.com only: the guest lives in the property&#39;s country. | [optional] |
| **stayed_with_host_before** | **Boolean** | Booking.com only: the guest stayed with you before (Booking.com&#39;s &#x60;hasStayWithPartnerBefore&#x60;). | [optional] |
| **joined_at** | **String** | When the guest joined the channel: year and month on Airbnb (&#x60;2021-04&#x60;), the year on Booking.com (&#x60;2018&#x60;). | [optional] |
| **observed_at** | **Time** | When Repull read it from Airbnb; on Booking.com, when Booking.com last updated the request. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GuestReputation.new(
  channel: null,
  verified: null,
  review_score: 4.9,
  review_count: 7,
  category_ratings: null,
  email_verified: true,
  phone_verified: false,
  completed_stays: 5+,
  has_no_show: false,
  has_past_misconduct: false,
  domestic: true,
  stayed_with_host_before: false,
  joined_at: 2021-04,
  observed_at: null
)
```

