package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

import java.util.ArrayList;
import java.util.List;

/**
 * Album Entity
 * Represents a photo/media album
 */
@Entity
@Table(name = "albums", indexes = {
    @Index(name = "idx_albums_group", columnList = "group_id"),
    @Index(name = "idx_albums_creator", columnList = "creator_id"),
    @Index(name = "idx_albums_status", columnList = "status")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Album extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "creator_id", nullable = false)
    private User creator;

    @Column(nullable = false, length = 255)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "cover_media_id")
    private Long coverMediaId;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private Post.Visibility visibility = Post.Visibility.GROUP;

    @Enumerated(EnumType.STRING)
    @Column(name = "sort_order", length = 20)
    @Builder.Default
    private SortOrder sortOrder = SortOrder.DATE_DESC;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private AlbumStatus status = AlbumStatus.ACTIVE;

    @OneToMany(mappedBy = "album", cascade = CascadeType.ALL)
    @Builder.Default
    private List<Media> mediaList = new ArrayList<>();

    /**
     * Sort Order Enum
     */
    public enum SortOrder {
        DATE_ASC,
        DATE_DESC,
        UPLOADER,
        MANUAL
    }

    /**
     * Album Status Enum
     */
    public enum AlbumStatus {
        ACTIVE,
        ARCHIVED,
        DELETED
    }

}
