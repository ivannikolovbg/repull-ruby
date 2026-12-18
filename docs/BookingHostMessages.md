# Repull::BookingHostMessages

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **about_host** | **Hash&lt;String, String&gt;** |  | [optional] |
| **neighbourhood** | **Hash&lt;String, String&gt;** |  | [optional] |
| **welcome** | **Hash&lt;String, String&gt;** |  | [optional] |
| **family_tips** | **Hash&lt;String, String&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostMessages.new(
  about_host: {&quot;en-gb&quot;:&quot;We are a family-run company renting apartments across Stockholm since 2015.&quot;,&quot;sv&quot;:&quot;Vi är ett familjeföretag som hyr ut lägenheter i Stockholm sedan 2015.&quot;},
  neighbourhood: {&quot;en-gb&quot;:&quot;Quiet street, five minutes from the metro.&quot;},
  welcome: null,
  family_tips: null
)
```

