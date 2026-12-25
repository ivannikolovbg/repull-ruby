# Repull::QuotesApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**get_quote**](QuotesApi.md#get_quote) | **GET** /v1/quotes | Price a stay |


## get_quote

> <Quote> get_quote(property_id, check_in, check_out, opts)

Price a stay

Returns the full price breakdown for a stay — nightly total, length-of-stay discount, cleaning fee, pet and other fees, taxes, and the total. Works for every workspace.  `pricingSource` says what the price is based on. `website`: the workspace has a booking website, and the quote is what a guest is charged there, with the site's markup, custom fees and tax overrides. `listing`: the workspace has no booking website (and no `website_id` was sent), so the quote is the host's own price for the listing: its nightly rates, length-of-stay discount, cleaning, pet and other fees, and its taxes. A listing-based quote does not include the guest fees a channel adds on its own side, such as Airbnb's or Booking.com's service fees, so it can be lower than the price a guest sees there. `pms`: the listing is managed in a PMS that quotes its own stays (Streamline VRS), so the quote is the PMS's live price, and `provider` names the PMS.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::QuotesApi.new
property_id = 56 # Integer | Repull property id — discover via `GET /v1/properties`.
check_in = Date.parse('2013-10-20') # Date | 
check_out = Date.parse('2013-10-20') # Date | 
opts = {
  guests: 56, # Integer | Party size. When sent, the listing must sleep at least this many; omit it to price the stay without a capacity check.
  pets: 56, # Integer | 
  website_id: 56 # Integer | Which booking website to price against. Defaults to the workspace's first website; a workspace with no website gets the listing's own price (`pricingSource: listing`).
}

begin
  # Price a stay
  result = api_instance.get_quote(property_id, check_in, check_out, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling QuotesApi->get_quote: #{e}"
end
```

#### Using the get_quote_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<Quote>, Integer, Hash)> get_quote_with_http_info(property_id, check_in, check_out, opts)

```ruby
begin
  # Price a stay
  data, status_code, headers = api_instance.get_quote_with_http_info(property_id, check_in, check_out, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <Quote>
rescue Repull::ApiError => e
  puts "Error when calling QuotesApi->get_quote_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **Integer** | Repull property id — discover via &#x60;GET /v1/properties&#x60;. |  |
| **check_in** | **Date** |  |  |
| **check_out** | **Date** |  |  |
| **guests** | **Integer** | Party size. When sent, the listing must sleep at least this many; omit it to price the stay without a capacity check. | [optional] |
| **pets** | **Integer** |  | [optional][default to 0] |
| **website_id** | **Integer** | Which booking website to price against. Defaults to the workspace&#39;s first website; a workspace with no website gets the listing&#39;s own price (&#x60;pricingSource: listing&#x60;). | [optional] |

### Return type

[**Quote**](Quote.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json

