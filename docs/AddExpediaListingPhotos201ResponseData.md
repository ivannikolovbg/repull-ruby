# Repull::AddExpediaListingPhotos201ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **added** | [**Array&lt;AddExpediaListingPhotos201ResponseDataAddedInner&gt;**](AddExpediaListingPhotos201ResponseDataAddedInner.md) |  |  |
| **failed** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  |  |
| **skipped** | [**Array&lt;AddExpediaListingPhotos201ResponseDataSkippedInner&gt;**](AddExpediaListingPhotos201ResponseDataSkippedInner.md) | Present when reported: photos Expedia already held at the same URL, not added twice. | [optional] |
| **replaced** | [**Array&lt;AddExpediaListingPhotos201ResponseDataReplacedInner&gt;**](AddExpediaListingPhotos201ResponseDataReplacedInner.md) | Present when reported: an older copy of the same photo swapped for the new one (rooms, label and cover carried over, the old copy deleted). | [optional] |
| **replace_errors** | [**Array&lt;AddExpediaListingPhotos201ResponseDataReplaceErrorsInner&gt;**](AddExpediaListingPhotos201ResponseDataReplaceErrorsInner.md) | Present when reported: a swap that did not complete; the old copies were kept. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AddExpediaListingPhotos201ResponseData.new(
  added: null,
  failed: null,
  skipped: null,
  replaced: null,
  replace_errors: null
)
```

