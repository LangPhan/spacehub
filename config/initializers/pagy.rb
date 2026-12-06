require "pagy/extras/bootstrap"
require "pagy/extras/metadata"

Pagy::DEFAULT[:limit] = 9
Pagy::DEFAULT[:metadata] = %i[count page limit pages prev next]
