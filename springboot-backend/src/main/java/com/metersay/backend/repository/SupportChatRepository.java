package com.metersay.backend.repository;

import com.metersay.backend.entity.SupportChat;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SupportChatRepository extends JpaRepository<SupportChat, Long> {
    List<SupportChat> findByDriverIdOrderByCreatedAtAsc(Long driverId);
}

