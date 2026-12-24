import http from 'k6/http';
import { check, sleep } from 'k6';

/**
 * DEVMOB-AutoLocation Performance & Load Test (k6)
 * Validates the specification's < 500ms p95 latency target across 1,000+ vehicles.
 *
 * Run locally:
 *   k6 run infra/load-tests/fleet-search-load.js
 * Or via Docker:
 *   docker run --rm -i --network host grafana/k6 run - < infra/load-tests/fleet-search-load.js
 */
export const options = {
  stages: [
    { duration: '15s', target: 15 }, // Warm-up (populates Redis cache)
    { duration: '45s', target: 50 }, // Peak concurrent users
    { duration: '15s', target: 0 },  // Cool-down
  ],
  thresholds: {
    http_req_duration: ['p(95)<500', 'p(99)<800'],
    http_req_failed: ['rate<0.01'],
  },
};

const BASE_URL = __ENV.GATEWAY_URL || 'http://localhost:8080';

export default function () {
  // 1. Redis-cached vehicle search across 1,050+ vehicles
  const searchRes = http.get(
    `${BASE_URL}/api/v1/vehicles?category=ELECTRIC&city=Tunis&page=0&size=20`
  );
  check(searchRes, {
    'vehicle search status 200': (r) => r.status === 200,
    'vehicle search < 500ms': (r) => r.timings.duration < 500,
  });

  // 2. Geolocated Haversine search (within 25km of Tunis center)
  const geoRes = http.get(
    `${BASE_URL}/api/v1/vehicles?lat=36.8065&lng=10.1815&radiusKm=25&page=0&size=20`
  );
  check(geoRes, {
    'geolocated search status 200': (r) => r.status === 200,
    'geolocated search < 500ms': (r) => r.timings.duration < 500,
  });

  // 3. AI Smart Vehicle Recommendations (TND)
  const recRes = http.get(
    `${BASE_URL}/api/v1/vehicles/recommendations?city=Tunis&maxBudgetTnd=200&withChauffeur=true&preferEco=true`
  );
  check(recRes, {
    'recommendations status 200': (r) => r.status === 200,
    'recommendations < 500ms': (r) => r.timings.duration < 500,
  });

  sleep(0.5);
}
