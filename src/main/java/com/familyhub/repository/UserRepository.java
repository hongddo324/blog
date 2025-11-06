package com.familyhub.repository;

import com.familyhub.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * User Repository
 */
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    /**
     * Find user by email
     */
    Optional<User> findByEmail(String email);

    /**
     * Check if email exists
     */
    boolean existsByEmail(String email);

    /**
     * Find user by email and status
     */
    Optional<User> findByEmailAndStatus(String email, User.UserStatus status);

    /**
     * Find user with memberships
     */
    @Query("SELECT u FROM User u LEFT JOIN FETCH u.memberships WHERE u.id = :userId")
    Optional<User> findByIdWithMemberships(@Param("userId") Long userId);

}
