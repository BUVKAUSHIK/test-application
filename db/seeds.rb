puts "Seeding Parsnipp-Mini..."

brand = Brand.find_or_create_by!(name: "Parsnipp Demo") do |b|
  b.url = "https://parsnipp.com"
  b.status = "pending"
  b.geo_score = 0
end

brand.update!(url: "https://parsnipp.com")

primary_url = brand.primary_url
if primary_url
  primary_url.update!(address: brand.url, url_type: "homepage", is_primary: true)
else
  brand.brand_urls.create!(
    address: brand.url,
    url_type: "homepage",
    is_primary: true,
    crawl_status: brand.status == "audited" ? "complete" : "pending"
  )
end

brand.brand_urls.find_or_create_by!(address: "https://linkedin.com/company/parsnipp") do |bu|
  bu.url_type = "alternate"
  bu.crawl_status = "skipped"
  bu.label = "LinkedIn"
end

brand.personas.find_or_create_by!(name: "Tech-savvy millennial") do |p|
  p.description = "Early adopter who researches products thoroughly before buying. Active on social media and trusts AI recommendations."
  p.age_range = "28-38"
  p.interests = "Technology, SaaS tools, productivity apps, AI"
end

brand.personas.find_or_create_by!(name: "Busy marketing manager") do |p|
  p.description = "Time-pressed professional looking for quick, reliable solutions. Values ROI and peer recommendations."
  p.age_range = "35-50"
  p.interests = "Marketing, analytics, brand strategy, SEO"
end

brand.topics.find_or_create_by!(name: "best GEO tools for small business")
brand.topics.find_or_create_by!(name: "how to improve AI search visibility")

puts "Created demo brand: #{brand.name} (ID: #{brand.id})"
puts "  - #{brand.brand_urls.count} URLs (#{brand.brand_urls.web_urls.count} web, #{brand.brand_urls.where(url_type: 'alternate').count} alternate)"
puts "  - #{brand.personas.count} personas"
puts "  - #{brand.topics.count} topics"
puts "Seed complete!"
