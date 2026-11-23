package com.metersay.backend.repository;

import com.metersay.backend.entity.RideRejection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface RideRejectionRepository extends JpaRepository<RideRejection, Long> {
}

