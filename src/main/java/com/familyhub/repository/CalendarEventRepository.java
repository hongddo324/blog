package com.familyhub.repository;

import com.familyhub.entity.CalendarEvent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Calendar Event Repository
 */
@Repository
public interface CalendarEventRepository extends JpaRepository<CalendarEvent, Long> {

    /**
     * Find events by group and time range
     */
    @Query("SELECT e FROM CalendarEvent e " +
           "WHERE e.group.id = :groupId " +
           "AND e.startTime >= :startTime " +
           "AND e.endTime <= :endTime " +
           "AND e.status = 'ACTIVE' " +
           "ORDER BY e.startTime ASC")
    List<CalendarEvent> findByGroupIdAndTimeBetween(
        @Param("groupId") Long groupId,
        @Param("startTime") LocalDateTime startTime,
        @Param("endTime") LocalDateTime endTime
    );

    /**
     * Find upcoming events by group
     */
    @Query("SELECT e FROM CalendarEvent e " +
           "WHERE e.group.id = :groupId " +
           "AND e.startTime >= :now " +
           "AND e.status = 'ACTIVE' " +
           "ORDER BY e.startTime ASC")
    List<CalendarEvent> findUpcomingEventsByGroupId(
        @Param("groupId") Long groupId,
        @Param("now") LocalDateTime now
    );

}
