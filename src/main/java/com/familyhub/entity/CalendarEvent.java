package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Calendar Event Entity
 * Represents calendar events/schedules
 */
@Entity
@Table(name = "calendar_events", indexes = {
    @Index(name = "idx_calendar_events_group", columnList = "group_id"),
    @Index(name = "idx_calendar_events_author", columnList = "author_id"),
    @Index(name = "idx_calendar_events_start", columnList = "start_time"),
    @Index(name = "idx_calendar_events_end", columnList = "end_time"),
    @Index(name = "idx_calendar_events_status", columnList = "status")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CalendarEvent extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id", nullable = false)
    private User author;

    @Column(nullable = false, length = 255)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(length = 255)
    private String location;

    @Column(name = "start_time", nullable = false)
    private LocalDateTime startTime;

    @Column(name = "end_time", nullable = false)
    private LocalDateTime endTime;

    @Column(name = "is_all_day")
    @Builder.Default
    private Boolean isAllDay = false;

    @Column(name = "recurrence_rule", columnDefinition = "TEXT")
    private String recurrenceRule;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private Post.Visibility visibility = Post.Visibility.GROUP;

    @Column(name = "reminder_minutes")
    private Integer reminderMinutes;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private EventStatus status = EventStatus.ACTIVE;

    /**
     * Event Status Enum
     */
    public enum EventStatus {
        ACTIVE,
        CANCELLED,
        DELETED
    }

}
