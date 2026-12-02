# Repull::PublishListingExpediaRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **connection_id** | **String** | The Expedia connection (&#x60;expedia:&lt;id&gt;&#x60;, from &#x60;GET /v1/connect&#x60;). Needed only when the workspace has several. | [optional] |
| **property_id** | **String** | Existing Expedia property to fill. Omit to create a property. | [optional] |
| **room_type_id** | **String** | Existing room type to update (with &#x60;propertyId&#x60;). Omit to create one. | [optional] |
| **units** | **Integer** | Units the room type sells (the listing is one of them). | [optional] |
| **dry_run** | **Boolean** | Return the payloads and &#x60;missing&#x60; only; nothing is sent. | [optional] |
| **legal_entity** | **Hash&lt;String, Object&gt;** | Creating a property: the legal entity Partner Central asks for. | [optional] |
| **tax** | **Hash&lt;String, Object&gt;** | Creating a property: its tax registration. | [optional] |
| **cancellation_policy** | [**PublishListingExpediaRequestCancellationPolicy**](PublishListingExpediaRequestCancellationPolicy.md) |  | [optional] |
| **payment_methods** | **Hash&lt;String, Object&gt;** | Cards the property accepts, e.g. &#x60;{ \&quot;cards\&quot;: [\&quot;Visa\&quot;] }&#x60;. | [optional] |
| **publish** | **Boolean** | Creating a property: submit it for Expedia&#39;s review when done. | [optional] |
| **unit_number** | **String** | Registration form&#39;s apartment or unit number (default: the listing&#39;s). | [optional] |
| **host_type** | **String** | Registration form&#39;s host type (also acknowledges the registration statement). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PublishListingExpediaRequest.new(
  connection_id: null,
  property_id: null,
  room_type_id: null,
  units: null,
  dry_run: null,
  legal_entity: null,
  tax: null,
  cancellation_policy: null,
  payment_methods: null,
  publish: null,
  unit_number: null,
  host_type: null
)
```

