package com.familyhub.repository;

import com.familyhub.entity.Group;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Group Repository
 */
@Repository
public interface GroupRepository extends JpaRepository<Group, Long> {

    /**
     * Find groups by owner
     */
    List<Group> findByOwnerIdAndStatus(Long ownerId, Group.GroupStatus status);

    /**
     * Find group with owner
     */
    @Query("SELECT g FROM Group g LEFT JOIN FETCH g.owner WHERE g.id = :groupId")
    Optional<Group> findByIdWithOwner(@Param("groupId") Long groupId);

    /**
     * Find groups where user is a member
     */
    @Query("SELECT DISTINCT g FROM Group g " +
           "JOIN g.memberships m " +
           "WHERE m.user.id = :userId AND m.status = 'ACTIVE' AND g.status = 'ACTIVE'")
    List<Group> findGroupsByUserId(@Param("userId") Long userId);

    /**
     * Find group with memberships
     */
    @Query("SELECT g FROM Group g LEFT JOIN FETCH g.memberships WHERE g.id = :groupId")
    Optional<Group> findByIdWithMemberships(@Param("groupId") Long groupId);

}
