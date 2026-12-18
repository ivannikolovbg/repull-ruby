# Repull::BookingHostProfileUpdate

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

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileUpdate.new(
  name_or_company: Acme Stays,
  is_company_profile: null,
  host_location: null,
  built_date: null,
  renovated_date: null,
  renting_since: null,
  languages_spoken: [&quot;en-gb&quot;,&quot;sv&quot;],
  photo_url: null,
  messages: null
)
```

