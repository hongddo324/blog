package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Group Entity
 * Represents a family group
 */
@Entity
@Table(name = "groups", indexes = {
    @Index(name = "idx_groups_owner", columnList = "owner_id"),
    @Index(name = "idx_groups_kind", columnList = "kind"),
    @Index(name = "idx_groups_status", columnList = "status")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Group extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private GroupKind kind;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "avatar_url")
    private String avatarUrl;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "owner_id", nullable = false)
    private User owner;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(columnDefinition = "jsonb")
    @Builder.Default
    private Map<String, Object> settings = new HashMap<>();

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private GroupStatus status = GroupStatus.ACTIVE;

    @OneToMany(mappedBy = "group", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Membership> memberships = new ArrayList<>();

    /**
     * Group Kind Enum
     */
    public enum GroupKind {
        NUCLEAR,        // 우리 가족
        WIFE_FAMILY,    // 처가
        PARENT_FAMILY   // 친가
    }

    /**
     * Group Status Enum
     */
    public enum GroupStatus {
        ACTIVE,
        ARCHIVED,
        DELETED
    }

}
