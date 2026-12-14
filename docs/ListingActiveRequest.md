# Repull::ListingActiveRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **active** | **Boolean** | Target active state. &#x60;false&#x60; deactivates the listing and removes it from your billable listing count; &#x60;true&#x60; reactivates it. Free-tier workspaces are still subject to their listing cap. | [optional] |
| **unit_count** | **Integer** | Airbnb multi-unit: the identical units this listing sells. On a listing linked to Airbnb through a Full access connection, Repull sets the total on Airbnb, tags it with the Repull hotel id, and in the same step pushes the recount of the whole calendar window (units − bookings − units out of service; closed nights stay closed) to every channel in one batch, so nights holding reservations never reopen. After that every booking, change or cancellation sends the units left to Airbnb and Booking.com. Never turned on by Airbnb&#39;s or Booking.com&#39;s own counts. Refused with &#x60;422 airbnb_rejected&#x60; for an Airbnb &#x60;house&#x60; property type, &#x60;409 managed_by_pms&#x60; when a PMS owns the count, &#x60;403 listing_not_api_connected&#x60; without Full access. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingActiveRequest.new(
  active: null,
  unit_count: 3
)
```

