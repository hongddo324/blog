package com.familyhub.repository;

import com.familyhub.entity.Membership;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Membership Repository
 */
@Repository
public interface MembershipRepository extends JpaRepository<Membership, Membership.MembershipId> {

    /**
     * Find membership by user and group
     */
    @Query("SELECT m FROM Membership m WHERE m.user.id = :userId AND m.group.id = :groupId")
    Optional<Membership> findByUserIdAndGroupId(@Param("userId") Long userId, @Param("groupId") Long groupId);

    /**
     * Find memberships by user
     */
    @Query("SELECT m FROM Membership m JOIN FETCH m.group WHERE m.user.id = :userId AND m.status = 'ACTIVE'")
    List<Membership> findByUserIdAndStatusActive(@Param("userId") Long userId);

    /**
     * Find memberships by group
     */
    @Query("SELECT m FROM Membership m JOIN FETCH m.user WHERE m.group.id = :groupId AND m.status = 'ACTIVE'")
    List<Membership> findByGroupIdAndStatusActive(@Param("groupId") Long groupId);

    /**
     * Check if user is member of group
     */
    @Query("SELECT COUNT(m) > 0 FROM Membership m WHERE m.user.id = :userId AND m.group.id = :groupId AND m.status = 'ACTIVE'")
    boolean existsByUserIdAndGroupIdAndStatusActive(@Param("userId") Long userId, @Param("groupId") Long groupId);

    /**
     * Get user's role in group
     */
    @Query("SELECT m.role FROM Membership m WHERE m.user.id = :userId AND m.group.id = :groupId AND m.status = 'ACTIVE'")
    Optional<Membership.MembershipRole> findRoleByUserIdAndGroupId(@Param("userId") Long userId, @Param("groupId") Long groupId);

}
