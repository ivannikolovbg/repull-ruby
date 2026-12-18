# Repull::BookingHostProfileBulkUpdate

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name_or_company** | **String** | The host&#39;s name, or the company name. &#x60;\&quot;\&quot;&#x60; clears it. | [optional] |
| **is_company_profile** | **Boolean** | &#x60;true&#x60;: a company profile (name + logo); &#x60;false&#x60;: a person. | [optional] |
| **host_location** | **String** |  | [optional] |
| **built_date** | **Date** | YYYY-MM-DD. Booking.com cannot clear a date once set. | [optional] |
| **renovated_date** | **Date** | YYYY-MM-DD. | [optional] |
| **renting_since** | **Date** | YYYY-MM-DD. | [optional] |
| **languages_spoken** | **Array&lt;String&gt;** | Booking.com language codes; replaces the list, &#x60;[]&#x60; clears it. | [optional] |
| **photo_url** | **String** | http(s) URL of the host photo or logo (JPEG or PNG, up to 15 MB), downloaded by Repull and uploaded to Booking.com. &#x60;null&#x60; removes the photo. | [optional] |
| **messages** | [**BookingHostProfileUpdateMessages**](BookingHostProfileUpdateMessages.md) |  | [optional] |
| **property_ids** | **Array&lt;String&gt;** | Booking.com hotel ids. | [optional] |
| **listing_ids** | **Array&lt;String&gt;** | Repull listing ids; each is resolved to its Booking.com property. | [optional] |
| **all** | **Boolean** | &#x60;true&#x60;: every Booking.com property connected to this workspace. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileBulkUpdate.new(
  name_or_company: Acme Stays,
  is_company_profile: null,
  host_location: null,
  built_date: null,
  renovated_date: null,
  renting_since: null,
  languages_spoken: [en-gb, sv],
  photo_url: null,
  messages: null,
  property_ids: [&quot;17319836&quot;],
  listing_ids: null,
  all: null
)
```

