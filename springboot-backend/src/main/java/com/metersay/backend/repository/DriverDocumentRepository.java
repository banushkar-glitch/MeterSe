package com.metersay.backend.repository;

import com.metersay.backend.entity.DriverDocument;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface DriverDocumentRepository extends JpaRepository<DriverDocument, Long> {
    Optional<DriverDocument> findTopByDriverIdOrderByIdDesc(Long driverId);
}

