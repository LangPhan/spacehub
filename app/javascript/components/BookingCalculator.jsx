import React, { useEffect, useState } from "react";

const HOURS = Array.from({ length: 14 }, (_, idx) => {
  const hour = idx + 8;
  return `${String(hour).padStart(2, "0")}:00`;
});

function defaultTomorrowDate() {
  const d = new Date();
  d.setDate(d.getDate() + 1);
  return d.toISOString().split("T")[0];
}

export default function BookingCalculator({
  spaceSlug,
  hourlyRate,
  currency = "SGD",
  capacity = 10,
  signedIn = false,
  signInUrl = "/users/sign_in",
  bookingCreateUrl = "/bookings"
}) {
  const [date, setDate] = useState(defaultTomorrowDate);
  const [startHour, setStartHour] = useState("09:00");
  const [endHour, setEndHour] = useState("12:00");
  const [guestsCount, setGuestsCount] = useState(Math.min(4, capacity));
  const [notes, setNotes] = useState("");
  const [preview, setPreview] = useState(null);
  const [loading, setLoading] = useState(false);

  const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute("content") || "";
  const startTime = `${date} ${startHour}`;
  const endTime = `${date} ${endHour}`;

  useEffect(() => {
    let active = true;
    const controller = new AbortController();

    async function fetchPreview() {
      setLoading(true);
      try {
        const res = await fetch(`/api/v1/spaces/${encodeURIComponent(spaceSlug)}/price_preview`, {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Accept: "application/json",
            "X-CSRF-Token": csrfToken
          },
          body: JSON.stringify({
            start_time: startTime,
            end_time: endTime,
            guests_count: Number(guestsCount)
          }),
          signal: controller.signal
        });

        const data = await res.json();
        if (active) setPreview(data);
      } catch (err) {
        if (err.name !== "AbortError" && active) {
          setPreview(null);
        }
      } finally {
        if (active) setLoading(false);
      }
    }

    const timer = setTimeout(fetchPreview, 200);
    return () => {
      active = false;
      clearTimeout(timer);
      controller.abort();
    };
  }, [spaceSlug, startTime, endTime, guestsCount]);

  const canBook = Boolean(preview && preview.available && !loading);

  return (
    <div className="card border-0 shadow rounded-4 sticky-top" style={{ top: "1.5rem" }}>
      <div className="card-body p-4">
        <div className="d-flex justify-content-between align-items-baseline mb-3 pb-3 border-bottom">
          <div>
            <span className="fs-3 fw-bold text-primary">
              {currency} {Number(hourlyRate).toFixed(0)}
            </span>
            <span className="text-muted"> / hour</span>
          </div>
          <span className="badge text-bg-light border">Max {capacity} guests</span>
        </div>

        <form method="post" action={bookingCreateUrl} data-turbo="false">
          <input type="hidden" name="authenticity_token" value={csrfToken} />
          <input type="hidden" name="booking[space_slug]" value={spaceSlug} />
          <input type="hidden" name="booking[start_time]" value={startTime} />
          <input type="hidden" name="booking[end_time]" value={endTime} />

          <div className="mb-3">
            <label htmlFor="booking-date" className="form-label small fw-semibold">
              Date
            </label>
            <input
              id="booking-date"
              type="date"
              className="form-control"
              min={new Date().toISOString().split("T")[0]}
              value={date}
              onChange={(e) => setDate(e.target.value)}
              required
            />
          </div>

          <div className="row g-2 mb-3">
            <div className="col-6">
              <label htmlFor="booking-start" className="form-label small fw-semibold">
                Check-in
              </label>
              <select
                id="booking-start"
                className="form-select"
                value={startHour}
                onChange={(e) => setStartHour(e.target.value)}
              >
                {HOURS.slice(0, -1).map((h) => (
                  <option key={h} value={h}>
                    {h}
                  </option>
                ))}
              </select>
            </div>
            <div className="col-6">
              <label htmlFor="booking-end" className="form-label small fw-semibold">
                Check-out
              </label>
              <select
                id="booking-end"
                className="form-select"
                value={endHour}
                onChange={(e) => setEndHour(e.target.value)}
              >
                {HOURS.slice(1).map((h) => (
                  <option key={h} value={h}>
                    {h}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className="mb-3">
            <label htmlFor="booking-guests" className="form-label small fw-semibold">
              Guests
            </label>
            <input
              id="booking-guests"
              name="booking[guests_count]"
              type="number"
              min="1"
              max={capacity}
              className="form-control"
              value={guestsCount}
              onChange={(e) => setGuestsCount(e.target.value)}
              required
            />
          </div>

          <div className="mb-3">
            <label htmlFor="booking-notes" className="form-label small fw-semibold">
              Notes for Host (optional)
            </label>
            <textarea
              id="booking-notes"
              name="booking[notes]"
              rows="2"
              className="form-control"
              placeholder="AV setup, seating preference..."
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
            />
          </div>

          {/* Real-time Availability & Cost Breakdown */}
          <div className="bg-light rounded-3 p-3 mb-3 border" aria-live="polite">
            {loading ? (
              <p className="small text-muted mb-0">Checking live availability &amp; pricing...</p>
            ) : preview ? (
              <>
                <div className="d-flex justify-content-between align-items-center mb-2">
                  <span className="small fw-semibold">Slot Status</span>
                  {preview.available ? (
                    <span className="badge text-bg-success">
                      <i className="bi bi-check-circle me-1" aria-hidden="true" />
                      Available
                    </span>
                  ) : (
                    <span className="badge text-bg-danger">
                      <i className="bi bi-exclamation-triangle me-1" aria-hidden="true" />
                      Unavailable
                    </span>
                  )}
                </div>

                {preview.errors && preview.errors.length > 0 && (
                  <p className="small text-danger mb-2">{preview.errors.join(" ")}</p>
                )}

                {preview.hours > 0 && (
                  <div className="small">
                    <div className="d-flex justify-content-between mb-1">
                      <span className="text-muted">
                        {currency} {preview.hourly_rate.toFixed(2)} × {preview.hours} hrs
                      </span>
                      <span>
                        {currency} {preview.subtotal.toFixed(2)}
                      </span>
                    </div>
                    <div className="d-flex justify-content-between mb-1">
                      <span className="text-muted">Platform service fee (10%)</span>
                      <span>
                        {currency} {preview.service_fee.toFixed(2)}
                      </span>
                    </div>
                    <div className="d-flex justify-content-between mb-2">
                      <span className="text-muted">GST (9%)</span>
                      <span>
                        {currency} {preview.tax_amount.toFixed(2)}
                      </span>
                    </div>
                    <div className="d-flex justify-content-between fw-bold border-top pt-2 fs-6">
                      <span>Total</span>
                      <span className="text-primary">
                        {currency} {preview.total_amount.toFixed(2)}
                      </span>
                    </div>
                  </div>
                )}
              </>
            ) : (
              <p className="small text-muted mb-0">Select dates to calculate total.</p>
            )}
          </div>

          {signedIn ? (
            <button type="submit" className="btn btn-primary w-100 py-2 fw-semibold" disabled={!canBook}>
              <i className="bi bi-credit-card me-2" aria-hidden="true" />
              Proceed to Checkout
            </button>
          ) : (
            <a href={signInUrl} className="btn btn-primary w-100 py-2 fw-semibold">
              Sign in to Book
            </a>
          )}
        </form>
      </div>
    </div>
  );
}
