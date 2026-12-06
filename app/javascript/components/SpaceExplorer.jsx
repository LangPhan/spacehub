import React, { useEffect, useRef, useState } from "react";

const CATEGORY_OPTIONS = [
  { value: "all", label: "All Types" },
  { value: "coworking", label: "Coworking" },
  { value: "meeting_room", label: "Meeting Rooms" },
  { value: "event_hall", label: "Event Halls" },
  { value: "studio", label: "Studios" }
];

const HUB_PRESETS = [
  { label: "Marina Bay, SG", lat: 1.2834, lng: 103.8607 },
  { label: "Orchard Rd, SG", lat: 1.3048, lng: 103.8318 },
  { label: "District 1, HCMC", lat: 10.7769, lng: 106.7009 },
  { label: "Ba Dinh, Hanoi", lat: 21.0338, lng: 105.8142 }
];

function renderStars(rating) {
  const rounded = Math.round(Number(rating) || 0);
  return [1, 2, 3, 4, 5].map((i) => (
    <i
      key={i}
      className={`bi ${i <= rounded ? "bi-star-fill text-warning" : "bi-star text-muted"} small`}
      aria-hidden="true"
    />
  ));
}

export default function SpaceExplorer({
  initialSpaces = [],
  initialMeta = {},
  amenities = [],
  cities = [],
  initialFilters = {}
}) {
  const [spaces, setSpaces] = useState(initialSpaces);
  const [meta, setMeta] = useState(initialMeta);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [geoLabel, setGeoLabel] = useState("");

  const [filters, setFilters] = useState({
    q: initialFilters.q || "",
    city: initialFilters.city || "all",
    category: initialFilters.category || "all",
    min_capacity: initialFilters.min_capacity || "",
    max_price: initialFilters.max_price || "",
    sort: initialFilters.sort || "popular",
    lat: initialFilters.lat || "",
    lng: initialFilters.lng || "",
    radius: initialFilters.radius || "10",
    amenity_ids: (initialFilters.amenity_ids || []).map((id) => Number(id)),
    page: 1
  });

  const isInitialMount = useRef(true);
  const abortRef = useRef(null);

  useEffect(() => {
    if (isInitialMount.current) {
      isInitialMount.current = false;
      return;
    }

    const timer = setTimeout(() => {
      fetchSpaces(filters);
    }, 260);

    return () => clearTimeout(timer);
  }, [filters]);

  async function fetchSpaces(activeFilters) {
    if (abortRef.current) {
      abortRef.current.abort();
    }
    const controller = new AbortController();
    abortRef.current = controller;

    setLoading(true);
    setError(null);

    const params = new URLSearchParams();
    if (activeFilters.q) params.set("q", activeFilters.q);
    if (activeFilters.city && activeFilters.city !== "all") params.set("city", activeFilters.city);
    if (activeFilters.category && activeFilters.category !== "all") params.set("category", activeFilters.category);
    if (activeFilters.min_capacity) params.set("min_capacity", activeFilters.min_capacity);
    if (activeFilters.max_price) params.set("max_price", activeFilters.max_price);
    if (activeFilters.sort) params.set("sort", activeFilters.sort);
    if (activeFilters.lat && activeFilters.lng) {
      params.set("lat", activeFilters.lat);
      params.set("lng", activeFilters.lng);
      params.set("radius", activeFilters.radius || "10");
    }
    activeFilters.amenity_ids.forEach((id) => params.append("amenity_ids[]", String(id)));
    if (activeFilters.page > 1) params.set("page", String(activeFilters.page));

    const queryString = params.toString();
    const browserUrl = queryString ? `/spaces?${queryString}` : "/spaces";
    window.history.replaceState({}, "", browserUrl);

    try {
      const response = await fetch(`/api/v1/spaces?${queryString}`, {
        headers: { Accept: "application/json" },
        signal: controller.signal
      });
      if (!response.ok) throw new Error("Failed to load spaces");

      const payload = await response.json();
      setSpaces(payload.data || []);
      setMeta(payload.meta || {});
    } catch (err) {
      if (err.name !== "AbortError") {
        setError("Unable to load spaces right now. Please try again.");
      }
    } finally {
      setLoading(false);
    }
  }

  function updateFilter(key, value) {
    setFilters((prev) => ({ ...prev, [key]: value, page: 1 }));
  }

  function toggleAmenity(id) {
    setFilters((prev) => {
      const exists = prev.amenity_ids.includes(id);
      const next = exists
        ? prev.amenity_ids.filter((item) => item !== id)
        : [...prev.amenity_ids, id];
      return { ...prev, amenity_ids: next, page: 1 };
    });
  }

  function applyHubPreset(hub) {
    setGeoLabel(hub.label);
    setFilters((prev) => ({
      ...prev,
      city: "all",
      lat: String(hub.lat),
      lng: String(hub.lng),
      sort: "nearest",
      page: 1
    }));
  }

  function useBrowserLocation() {
    if (!navigator.geolocation) {
      setError("Geolocation is not supported by your browser.");
      return;
    }
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        setGeoLabel("Your current location");
        setFilters((prev) => ({
          ...prev,
          city: "all",
          lat: pos.coords.latitude.toFixed(6),
          lng: pos.coords.longitude.toFixed(6),
          sort: "nearest",
          page: 1
        }));
      },
      () => {
        setError("Location permission denied. Try one of the regional hub presets.");
      }
    );
  }

  function clearGeo() {
    setGeoLabel("");
    setFilters((prev) => ({
      ...prev,
      lat: "",
      lng: "",
      sort: prev.sort === "nearest" ? "popular" : prev.sort,
      page: 1
    }));
  }

  function resetAll() {
    setGeoLabel("");
    setFilters({
      q: "",
      city: "all",
      category: "all",
      min_capacity: "",
      max_price: "",
      sort: "popular",
      lat: "",
      lng: "",
      radius: "10",
      amenity_ids: [],
      page: 1
    });
  }

  const nearbyActive = Boolean(filters.lat && filters.lng);

  return (
    <div>
      {/* Filter Card */}
      <section className="card border-0 shadow-sm mb-4" aria-label="Space filters">
        <div className="card-body p-4">
          <div className="row g-3 align-items-end">
            <div className="col-md-4">
              <label htmlFor="explorer-search" className="form-label small fw-semibold text-muted">
                Keyword or Address
              </label>
              <div className="input-group">
                <span className="input-group-text bg-white">
                  <i className="bi bi-search text-muted" aria-hidden="true" />
                </span>
                <input
                  id="explorer-search"
                  type="search"
                  className="form-control"
                  placeholder="Marina Bay, studio, loft..."
                  value={filters.q}
                  onChange={(e) => updateFilter("q", e.target.value)}
                />
              </div>
            </div>

            <div className="col-6 col-md-2">
              <label htmlFor="explorer-city" className="form-label small fw-semibold text-muted">
                City
              </label>
              <select
                id="explorer-city"
                className="form-select"
                value={filters.city}
                onChange={(e) => updateFilter("city", e.target.value)}
              >
                <option value="all">All Cities</option>
                {cities.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </div>

            <div className="col-6 col-md-2">
              <label htmlFor="explorer-capacity" className="form-label small fw-semibold text-muted">
                Min Guests
              </label>
              <input
                id="explorer-capacity"
                type="number"
                min="1"
                className="form-control"
                placeholder="e.g. 8"
                value={filters.min_capacity}
                onChange={(e) => updateFilter("min_capacity", e.target.value)}
              />
            </div>

            <div className="col-6 col-md-2">
              <label htmlFor="explorer-max-price" className="form-label small fw-semibold text-muted">
                Max Rate / hr
              </label>
              <input
                id="explorer-max-price"
                type="number"
                min="1"
                className="form-control"
                placeholder="e.g. 120"
                value={filters.max_price}
                onChange={(e) => updateFilter("max_price", e.target.value)}
              />
            </div>

            <div className="col-6 col-md-2">
              <label htmlFor="explorer-sort" className="form-label small fw-semibold text-muted">
                Sort By
              </label>
              <select
                id="explorer-sort"
                className="form-select"
                value={filters.sort}
                onChange={(e) => updateFilter("sort", e.target.value)}
              >
                {nearbyActive && <option value="nearest">Nearest First</option>}
                <option value="popular">Most Popular</option>
                <option value="rating">Highest Rated</option>
                <option value="price_asc">Price: Low to High</option>
                <option value="price_desc">Price: High to Low</option>
                <option value="newest">Newest</option>
              </select>
            </div>
          </div>

          {/* Category Pills */}
          <div className="d-flex flex-wrap gap-2 mt-3 pt-3 border-top align-items-center">
            <span className="small fw-semibold text-muted me-1">Type:</span>
            {CATEGORY_OPTIONS.map((cat) => (
              <button
                key={cat.value}
                type="button"
                onClick={() => updateFilter("category", cat.value)}
                className={`btn btn-sm rounded-pill ${
                  filters.category === cat.value ? "btn-primary" : "btn-outline-secondary"
                }`}
              >
                {cat.label}
              </button>
            ))}
          </div>

          {/* Geo Proximity Bar */}
          <div className="d-flex flex-wrap gap-2 mt-3 align-items-center">
            <span className="small fw-semibold text-muted me-1">
              <i className="bi bi-geo-alt-fill text-secondary me-1" aria-hidden="true" />
              Nearby Hubs:
            </span>
            {HUB_PRESETS.map((hub) => (
              <button
                key={hub.label}
                type="button"
                onClick={() => applyHubPreset(hub)}
                className={`btn btn-sm rounded-pill ${
                  geoLabel === hub.label ? "btn-secondary text-white" : "btn-light border"
                }`}
              >
                {hub.label}
              </button>
            ))}
            <button
              type="button"
              onClick={useBrowserLocation}
              className="btn btn-sm btn-outline-primary rounded-pill"
            >
              <i className="bi bi-crosshair me-1" aria-hidden="true" />
              My Location
            </button>

            {nearbyActive && (
              <div className="d-flex align-items-center gap-2 ms-md-auto bg-light px-3 py-1 rounded-pill border">
                <label htmlFor="geo-radius" className="small fw-semibold mb-0">
                  Radius: {filters.radius} km
                </label>
                <input
                  id="geo-radius"
                  type="range"
                  min="2"
                  max="30"
                  step="1"
                  value={filters.radius}
                  onChange={(e) => updateFilter("radius", e.target.value)}
                  className="form-range mb-0"
                  style={{ width: "110px" }}
                />
                <button
                  type="button"
                  onClick={clearGeo}
                  className="btn btn-sm btn-link text-danger p-0 text-decoration-none"
                  aria-label="Clear proximity filter"
                >
                  <i className="bi bi-x-circle-fill" aria-hidden="true" />
                </button>
              </div>
            )}
          </div>

          {/* Amenities Multi-Select */}
          {amenities.length > 0 && (
            <div className="d-flex flex-wrap gap-2 mt-3 align-items-center">
              <span className="small fw-semibold text-muted me-1">Amenities:</span>
              {amenities.map((amenity) => {
                const selected = filters.amenity_ids.includes(amenity.id);
                return (
                  <button
                    key={amenity.id}
                    type="button"
                    onClick={() => toggleAmenity(amenity.id)}
                    aria-pressed={selected}
                    className={`btn btn-sm amenity-pill ${
                      selected ? "btn-dark" : "btn-outline-secondary"
                    }`}
                  >
                    <i className={`bi ${amenity.icon} me-1`} aria-hidden="true" />
                    {amenity.name}
                  </button>
                );
              })}
            </div>
          )}
        </div>
      </section>

      {/* Results Header */}
      <div className="d-flex justify-content-between align-items-center mb-3" aria-live="polite">
        <p className="mb-0 text-muted small">
          Showing <strong>{spaces.length}</strong> of <strong>{meta.count ?? spaces.length}</strong> spaces
          {geoLabel ? ` near ${geoLabel}` : ""}
        </p>
        <button type="button" onClick={resetAll} className="btn btn-sm btn-link text-decoration-none">
          Reset all filters
        </button>
      </div>

      {error && (
        <div className="alert alert-danger" role="alert">
          {error}
        </div>
      )}

      {/* Results Grid */}
      {loading ? (
        <div className="row g-4" aria-label="Loading spaces">
          {[1, 2, 3, 4, 5, 6].map((n) => (
            <div className="col-md-6 col-lg-4" key={n}>
              <div className="card border-0 shadow-sm h-100">
                <div className="skeleton-box" style={{ height: "210px" }} />
                <div className="card-body">
                  <div className="skeleton-box mb-2" style={{ height: "20px", width: "70%" }} />
                  <div className="skeleton-box mb-3" style={{ height: "14px", width: "50%" }} />
                  <div className="skeleton-box" style={{ height: "32px", width: "100%" }} />
                </div>
              </div>
            </div>
          ))}
        </div>
      ) : spaces.length === 0 ? (
        <div className="text-center py-5 bg-white rounded-4 border">
          <i className="bi bi-building-slash display-4 text-muted" aria-hidden="true" />
          <h3 className="h5 mt-3">No matching spaces found</h3>
          <p className="text-muted small mb-3">Try expanding your search radius or removing an amenity filter.</p>
          <button type="button" onClick={resetAll} className="btn btn-primary btn-sm">
            Clear Filters
          </button>
        </div>
      ) : (
        <div className="row g-4">
          {spaces.map((space) => (
            <div className="col-md-6 col-lg-4" key={space.id}>
              <article className="card space-card h-100 shadow-sm rounded-4 overflow-hidden">
                <div className="position-relative">
                  <img
                    src={space.image_url}
                    alt={`${space.name} in ${space.city}`}
                    className="card-img-top space-card-img"
                    loading="lazy"
                  />
                  <span className="badge bg-dark bg-opacity-75 position-absolute top-0 start-0 m-3">
                    {space.category_label}
                  </span>
                  {space.distance_km !== null && space.distance_km !== undefined && (
                    <span className="badge bg-secondary position-absolute top-0 end-0 m-3">
                      <i className="bi bi-geo-alt me-1" aria-hidden="true" />
                      {space.distance_km} km away
                    </span>
                  )}
                </div>

                <div className="card-body d-flex flex-column">
                  <div className="d-flex justify-content-between align-items-start mb-1">
                    <h2 className="h5 card-title fw-bold mb-0">
                      <a href={space.url} className="text-decoration-none text-dark stretched-link">
                        {space.name}
                      </a>
                    </h2>
                  </div>

                  <p className="text-muted small mb-2">
                    <i className="bi bi-pin-map me-1" aria-hidden="true" />
                    {space.city}, {space.country} · Up to {space.capacity} guests
                  </p>

                  <div className="d-flex align-items-center gap-1 mb-3">
                    {renderStars(space.average_rating)}
                    <span className="small fw-semibold ms-1">
                      {Number(space.average_rating).toFixed(1)}
                    </span>
                    <span className="text-muted small">({space.bookings_count} bookings)</span>
                  </div>

                  <div className="d-flex flex-wrap gap-1 mb-3">
                    {(space.amenities || []).slice(0, 3).map((a) => (
                      <span key={a.id} className="badge text-bg-light border fw-normal">
                        <i className={`bi ${a.icon} me-1`} aria-hidden="true" />
                        {a.name}
                      </span>
                    ))}
                  </div>

                  <div className="mt-auto pt-3 border-top d-flex justify-content-between align-items-center">
                    <div>
                      <span className="fs-5 fw-bold text-primary">
                        {space.currency} {Number(space.hourly_rate).toFixed(0)}
                      </span>
                      <span className="text-muted small"> / hour</span>
                    </div>
                    <span className="btn btn-sm btn-outline-primary">View Details</span>
                  </div>
                </div>
              </article>
            </div>
          ))}
        </div>
      )}

      {/* Pagination */}
      {meta.pages > 1 && (
        <nav className="mt-4 d-flex justify-content-center" aria-label="Space pagination">
          <ul className="pagination">
            <li className={`page-item ${!meta.prev ? "disabled" : ""}`}>
              <button
                type="button"
                className="page-link"
                disabled={!meta.prev}
                onClick={() => setFilters((prev) => ({ ...prev, page: meta.prev }))}
              >
                Previous
              </button>
            </li>
            {Array.from({ length: meta.pages }, (_, idx) => idx + 1).map((pageNum) => (
              <li key={pageNum} className={`page-item ${meta.page === pageNum ? "active" : ""}`}>
                <button
                  type="button"
                  className="page-link"
                  onClick={() => setFilters((prev) => ({ ...prev, page: pageNum }))}
                >
                  {pageNum}
                </button>
              </li>
            ))}
            <li className={`page-item ${!meta.next ? "disabled" : ""}`}>
              <button
                type="button"
                className="page-link"
                disabled={!meta.next}
                onClick={() => setFilters((prev) => ({ ...prev, page: meta.next }))}
              >
                Next
              </button>
            </li>
          </ul>
        </nav>
      )}
    </div>
  );
}
