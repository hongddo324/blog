package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

/**
 * Comment Entity
 * Represents comments on posts, events, albums, etc.
 */
@Entity
@Table(name = "comments", indexes = {
    @Index(name = "idx_comments_entity", columnList = "entity_type, entity_id"),
    @Index(name = "idx_comments_author", columnList = "author_id"),
    @Index(name = "idx_comments_parent", columnList = "parent_id"),
    @Index(name = "idx_comments_created", columnList = "created_at")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Comment extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Enumerated(EnumType.STRING)
    @Column(name = "entity_type", nullable = false, length = 20)
    private EntityType entityType;

    @Column(name = "entity_id", nullable = false)
    private Long entityId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id", nullable = false)
    private User author;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Comment parent;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String content;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private CommentStatus status = CommentStatus.ACTIVE;

    /**
     * Entity Type Enum
     */
    public enum EntityType {
        POST,
        EVENT,
        ALBUM
    }

    /**
     * Comment Status Enum
     */
    public enum CommentStatus {
        ACTIVE,
        HIDDEN,
        DELETED
    }

}
