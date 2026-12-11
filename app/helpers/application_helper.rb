module ApplicationHelper
  # Navigation link that marks the current page with aria-current.
  def nav_link(label, path, **options)
    options[:"aria-current"] = "page" if current_page?(path)
    link_to label, path, **options
  end

  # schema.org data for Google: who the business is, where it is and what it costs.
  # Keep it in step with the footer and the price list.
  def local_business_json_ld
    data = {
      "@context": "https://schema.org",
      "@type": "ProfessionalService",
      name: "Webovat",
      description: "Tvorba webových stránek na míru pro živnostníky a malé firmy.",
      url: "https://webovat.cz/",
      email: "patrik.smuda@seznam.cz",
      founder: { "@type": "Person", name: "Patrik Smuda" },
      address: {
        "@type": "PostalAddress",
        streetAddress: "Matěje Kopeckého 602/30",
        addressLocality: "Ostrava-Poruba",
        postalCode: "708 00",
        addressCountry: "CZ"
      },
      areaServed: [
        { "@type": "City", name: "Ostrava" },
        { "@type": "AdministrativeArea", name: "Moravskoslezský kraj" },
        { "@type": "Country", name: "Česko" }
      ],
      priceRange: "od 5 490 Kč",
      makesOffer: {
        "@type": "Offer",
        name: "Web na míru (jednostránkový)",
        priceSpecification: { "@type": "PriceSpecification", minPrice: 5490, priceCurrency: "CZK" }
      }
    }
    # to_json escapes <, > and & so the data cannot close the script tag.
    tag.script(data.to_json.html_safe, type: "application/ld+json")
  end
end
