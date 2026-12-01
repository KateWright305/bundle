json.extract! recipient, :id, :title, :address, :overview, :created_at, :updated_at
json.url recipient_url(recipient, format: :json)
