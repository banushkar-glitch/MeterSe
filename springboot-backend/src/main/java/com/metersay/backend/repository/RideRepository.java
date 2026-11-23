package com.metersay.backend.repository;

import com.metersay.backend.entity.Ride;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public interface RideRepository extends JpaRepository<Ride, Long> {

    Optional<Ride> findTopByStatusOrderByCreatedAtDesc(String status);

    List<Ride> findByCustomerIdOrderByCreatedAtDesc(Long customerId);

    @Query(value = "SELECT r.id, r.customer_id, r.driver_id, r.pickup_address, r.drop_address, " +
            "COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS pickup_lat, " +
            "COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS pickup_lng, " +
            "COALESCE(r.drop_latitude, CAST(r.drop_lat AS double precision)) AS drop_lat, " +
            "COALESCE(r.drop_longitude, CAST(r.drop_lng AS double precision)) AS drop_lng, " +
            "r.distance_km, r.fare, r.status, r.otp, r.created_at, " +
            "COALESCE(u.name, 'Customer') AS customer_name, " +
            "COALESCE(u.phone_number, '') AS customer_phone " +
            "FROM rides r " +
            "LEFT JOIN users u ON r.customer_id = u.id " +
            "WHERE (UPPER(r.status) = 'SEARCHING' OR UPPER(r.status) = 'SEARCHING_DRIVER') " +
            "ORDER BY r.created_at DESC LIMIT 1", nativeQuery = true)
    Map<String, Object> findNewestSearchingRideWithCustomerName();

    @Query(value = "SELECT r.id, r.customer_id, r.driver_id, r.pickup_address, r.drop_address, " +
            "COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS pickup_lat, " +
            "COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS pickup_lng, " +
            "COALESCE(r.drop_latitude, CAST(r.drop_lat AS double precision)) AS drop_lat, " +
            "COALESCE(r.drop_longitude, CAST(r.drop_lng AS double precision)) AS drop_lng, " +
            "r.distance_km, r.fare, r.status, r.otp, r.created_at, " +
            "COALESCE(u.name, 'Customer') AS customer_name, " +
            "COALESCE(u.phone_number, '') AS customer_phone " +
            "FROM rides r " +
            "LEFT JOIN users u ON r.customer_id = u.id " +
            "WHERE (UPPER(r.status) = 'SEARCHING' OR UPPER(r.status) = 'SEARCHING_DRIVER') " +
            "AND (:driverId IS NULL OR NOT EXISTS (" +
            "  SELECT 1 FROM ride_rejections rr WHERE rr.ride_id = r.id AND rr.driver_id = :driverId" +
            ")) " +
            "ORDER BY r.created_at DESC LIMIT 1", nativeQuery = true)
    Map<String, Object> findNewestSearchingRideExcludingRejected(@Param("driverId") Long driverId);

    @Query(value = "SELECT r.id, r.customer_id, r.driver_id, r.pickup_address, r.drop_address, " +
            "COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS pickup_lat, " +
            "COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS pickup_lng, " +
            "COALESCE(r.drop_latitude, CAST(r.drop_lat AS double precision)) AS drop_lat, " +
            "COALESCE(r.drop_longitude, CAST(r.drop_lng AS double precision)) AS drop_lng, " +
            "r.distance_km, r.fare, r.status, r.otp, r.created_at, " +
            "COALESCE(u.name, 'Customer') AS customer_name, " +
            "COALESCE(u.phone_number, '') AS customer_phone, " +
            "(6371000 * acos(LEAST(1.0, GREATEST(-1.0, " +
            "  cos(radians(CAST(:lat AS double precision))) * cos(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) * " +
            "  cos(radians(CAST(COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS double precision)) - radians(CAST(:lng AS double precision))) + " +
            "  sin(radians(CAST(:lat AS double precision))) * sin(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) " +
            ")))) AS distance_meters " +
            "FROM rides r " +
            "LEFT JOIN users u ON r.customer_id = u.id " +
            "WHERE (UPPER(r.status) = 'SEARCHING' OR UPPER(r.status) = 'SEARCHING_DRIVER') " +
            "AND (r.pickup_lat IS NOT NULL OR r.pickup_latitude IS NOT NULL) " +
            "AND (6371000 * acos(LEAST(1.0, GREATEST(-1.0, " +
            "  cos(radians(CAST(:lat AS double precision))) * cos(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) * " +
            "  cos(radians(CAST(COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS double precision)) - radians(CAST(:lng AS double precision))) + " +
            "  sin(radians(CAST(:lat AS double precision))) * sin(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) " +
            ")))) <= CAST(:rangeMeters AS double precision) " +
            "AND (:driverId IS NULL OR NOT EXISTS (" +
            "  SELECT 1 FROM ride_rejections rr WHERE rr.ride_id = r.id AND rr.driver_id = :driverId" +
            ")) " +
            "ORDER BY distance_meters ASC, r.created_at DESC LIMIT 1", nativeQuery = true)
    Map<String, Object> findNewestSearchingRideNearby(
            @Param("lat") Double lat,
            @Param("lng") Double lng,
            @Param("rangeMeters") Double rangeMeters,
            @Param("driverId") Long driverId
    );

    @Query(value = "SELECT r.id, r.customer_id, r.driver_id, r.pickup_address, r.drop_address, " +
            "COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS pickup_lat, " +
            "COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS pickup_lng, " +
            "COALESCE(r.drop_latitude, CAST(r.drop_lat AS double precision)) AS drop_lat, " +
            "COALESCE(r.drop_longitude, CAST(r.drop_lng AS double precision)) AS drop_lng, " +
            "r.distance_km, r.fare, r.status, r.otp, r.created_at, " +
            "COALESCE(u.name, 'Customer') AS customer_name, " +
            "COALESCE(u.phone_number, '') AS customer_phone, " +
            "(6371000 * acos(LEAST(1.0, GREATEST(-1.0, " +
            "  cos(radians(CAST(:lat AS double precision))) * cos(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) * " +
            "  cos(radians(CAST(COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS double precision)) - radians(CAST(:lng AS double precision))) + " +
            "  sin(radians(CAST(:lat AS double precision))) * sin(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) " +
            ")))) AS distance_meters " +
            "FROM rides r " +
            "LEFT JOIN users u ON r.customer_id = u.id " +
            "WHERE (UPPER(r.status) = 'SEARCHING' OR UPPER(r.status) = 'SEARCHING_DRIVER') " +
            "AND r.driver_id IS NULL " +
            "AND (r.pickup_lat IS NOT NULL OR r.pickup_latitude IS NOT NULL) " +
            "AND (6371000 * acos(LEAST(1.0, GREATEST(-1.0, " +
            "  cos(radians(CAST(:lat AS double precision))) * cos(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) * " +
            "  cos(radians(CAST(COALESCE(r.pickup_longitude, CAST(r.pickup_lng AS double precision)) AS double precision)) - radians(CAST(:lng AS double precision))) + " +
            "  sin(radians(CAST(:lat AS double precision))) * sin(radians(CAST(COALESCE(r.pickup_latitude, CAST(r.pickup_lat AS double precision)) AS double precision))) " +
            ")))) <= CAST(:maxRangeMeters AS double precision) " +
            "AND (:driverId IS NULL OR NOT EXISTS (" +
            "  SELECT 1 FROM ride_rejections rr WHERE rr.ride_id = r.id AND (rr.driver_id = :driverId OR (:userEntityId IS NOT NULL AND rr.driver_id = :userEntityId))" +
            ")) " +
            "ORDER BY distance_meters ASC, r.created_at DESC", nativeQuery = true)
    List<Map<String, Object>> findSearchingRidesWithinRange(
            @Param("lat") Double lat,
            @Param("lng") Double lng,
            @Param("maxRangeMeters") Double maxRangeMeters,
            @Param("driverId") Long driverId,
            @Param("userEntityId") Long userEntityId
    );

    @Query(value = "SELECT COUNT(u.id) " +
            "FROM users u " +
            "WHERE UPPER(u.role) = 'DRIVER' " +
            "AND u.is_available = true " +
            "AND u.current_latitude IS NOT NULL " +
            "AND u.current_longitude IS NOT NULL " +
            "AND (6371000 * acos(LEAST(1.0, GREATEST(-1.0, " +
            "  cos(radians(CAST(:pickupLat AS double precision))) * cos(radians(u.current_latitude)) * " +
            "  cos(radians(u.current_longitude) - radians(CAST(:pickupLng AS double precision))) + " +
            "  sin(radians(CAST(:pickupLat AS double precision))) * sin(radians(u.current_latitude)) " +
            ")))) <= CAST(:radiusMeters AS double precision) " +
            "AND NOT EXISTS (" +
            "  SELECT 1 FROM ride_rejections rr " +
            "  WHERE rr.ride_id = :rideId " +
            "  AND (rr.driver_id = u.id OR rr.driver_id IN (SELECT d.id FROM drivers d WHERE d.phone = u.phone_number))" +
            ")", nativeQuery = true)
    Long countEligibleDriversNearby(
            @Param("pickupLat") Double pickupLat,
            @Param("pickupLng") Double pickupLng,
            @Param("radiusMeters") Double radiusMeters,
            @Param("rideId") Long rideId
    );

    @Query(value = "SELECT id, pickup_address, drop_address, fare, distance_km, status, completed_at, created_at " +
            "FROM rides WHERE (driver_id = :driverId OR (:userEntityId IS NOT NULL AND driver_id = :userEntityId)) " +
            "AND (UPPER(status) = 'COMPLETED' OR UPPER(status) = 'RIDE_COMPLETED') " +
            "AND (:filter = 'all' " +
            "  OR (:filter = 'today' AND (DATE(completed_at) = CURRENT_DATE OR (completed_at IS NULL AND DATE(created_at) = CURRENT_DATE))) " +
            "  OR (:filter = 'weekly' AND (completed_at >= NOW() - INTERVAL '7 days' OR (completed_at IS NULL AND created_at >= NOW() - INTERVAL '7 days'))) " +
            "  OR (:filter = 'monthly' AND (completed_at >= NOW() - INTERVAL '30 days' OR (completed_at IS NULL AND created_at >= NOW() - INTERVAL '30 days')))) " +
            "ORDER BY COALESCE(completed_at, created_at) DESC", nativeQuery = true)
    List<Map<String, Object>> findDriverTripsByFilter(
            @Param("driverId") Long driverId,
            @Param("userEntityId") Long userEntityId,
            @Param("filter") String filter
    );

    @Query(value = "SELECT COUNT(*) AS total_trips, COALESCE(SUM(fare), 0) AS total_earnings, COALESCE(SUM(distance_km), 0) AS total_distance " +
            "FROM rides WHERE (driver_id = :driverId OR (:userEntityId IS NOT NULL AND driver_id = :userEntityId)) " +
            "AND (UPPER(status) = 'COMPLETED' OR UPPER(status) = 'RIDE_COMPLETED') " +
            "AND (:filter = 'all' " +
            "  OR (:filter = 'today' AND (DATE(completed_at) = CURRENT_DATE OR (completed_at IS NULL AND DATE(created_at) = CURRENT_DATE))) " +
            "  OR (:filter = 'weekly' AND (completed_at >= NOW() - INTERVAL '7 days' OR (completed_at IS NULL AND created_at >= NOW() - INTERVAL '7 days'))) " +
            "  OR (:filter = 'monthly' AND (completed_at >= NOW() - INTERVAL '30 days' OR (completed_at IS NULL AND created_at >= NOW() - INTERVAL '30 days'))))", nativeQuery = true)
    Map<String, Object> findDriverTripSummaryByFilter(
            @Param("driverId") Long driverId,
            @Param("userEntityId") Long userEntityId,
            @Param("filter") String filter
    );
}
