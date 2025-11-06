package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

import java.util.ArrayList;
import java.util.List;

/**
 * Post Entity
 * Represents a feed post
 */
@Entity
@Table(name = "posts", indexes = {
    @Index(name = "idx_posts_group", columnList = "group_id"),
    @Index(name = "idx_posts_author", columnList = "author_id"),
    @Index(name = "idx_posts_created", columnList = "created_at"),
    @Index(name = "idx_posts_status", columnList = "status")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Post extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id", nullable = false)
    private User author;

    @Column(columnDefinition = "TEXT")
    private String content;

    @Column(length = 255)
    private String location;

    @Column(length = 50)
    private String mood;

    @Column(length = 50)
    private String activity;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private Visibility visibility = Visibility.GROUP;

    @Column(name = "comments_enabled")
    @Builder.Default
    private Boolean commentsEnabled = true;

    @Column(name = "download_enabled")
    @Builder.Default
    private Boolean downloadEnabled = true;

    @Column(name = "is_pinned")
    @Builder.Default
    private Boolean isPinned = false;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private PostStatus status = PostStatus.ACTIVE;

    @OneToMany(mappedBy = "post", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Media> mediaList = new ArrayList<>();

    /**
     * Visibility Enum
     */
    public enum Visibility {
        GROUP,      // 그룹 전체
        NUCLEAR,    // 핵가족만
        SPECIFIC,   // 특정 멤버만
        PRIVATE     // 비공개 (나만)
    }

    /**
     * Post Status Enum
     */
    public enum PostStatus {
        ACTIVE,
        HIDDEN,
        DELETED,
        REPORTED
    }

}
