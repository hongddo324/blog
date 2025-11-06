package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.HashMap;
import java.util.Map;

/**
 * Media Entity
 * Represents uploaded media files (images, videos, etc.)
 */
@Entity
@Table(name = "media", indexes = {
    @Index(name = "idx_media_post", columnList = "post_id"),
    @Index(name = "idx_media_album", columnList = "album_id"),
    @Index(name = "idx_media_uploader", columnList = "uploader_id"),
    @Index(name = "idx_media_hash", columnList = "file_hash"),
    @Index(name = "idx_media_type", columnList = "type")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Media extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "post_id")
    private Post post;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "album_id")
    private Album album;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "uploader_id", nullable = false)
    private User uploader;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private MediaType type;

    @Column(name = "file_path", nullable = false, columnDefinition = "TEXT")
    private String filePath;

    @Column(name = "thumbnail_path", columnDefinition = "TEXT")
    private String thumbnailPath;

    @Column(name = "original_filename", length = 255)
    private String originalFilename;

    @Column(name = "mime_type", length = 100)
    private String mimeType;

    @Column(name = "file_size")
    private Long fileSize;

    @Column(name = "file_hash", length = 64)
    private String fileHash;

    private Integer width;

    private Integer height;

    private Integer duration;  // For videos (in seconds)

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "exif_data", columnDefinition = "jsonb")
    @Builder.Default
    private Map<String, Object> exifData = new HashMap<>();

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private MediaStatus status = MediaStatus.ACTIVE;

    /**
     * Media Type Enum
     */
    public enum MediaType {
        IMAGE,
        VIDEO,
        FILE
    }

    /**
     * Media Status Enum
     */
    public enum MediaStatus {
        ACTIVE,
        PROCESSING,
        DELETED
    }

}
