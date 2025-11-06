package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

/**
 * Membership Entity
 * Represents user-group relationship with role
 */
@Entity
@Table(name = "memberships", indexes = {
    @Index(name = "idx_memberships_user", columnList = "user_id"),
    @Index(name = "idx_memberships_group", columnList = "group_id"),
    @Index(name = "idx_memberships_role", columnList = "role")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Membership extends BaseEntity {

    @EmbeddedId
    private MembershipId id;

    @ManyToOne(fetch = FetchType.LAZY)
    @MapsId("userId")
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @MapsId("groupId")
    @JoinColumn(name = "group_id")
    private Group group;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private MembershipRole role;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private MembershipStatus status = MembershipStatus.ACTIVE;

    /**
     * Membership ID (Composite Primary Key)
     */
    @Embeddable
    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @EqualsAndHashCode
    public static class MembershipId implements Serializable {
        @Column(name = "user_id")
        private Long userId;

        @Column(name = "group_id")
        private Long groupId;
    }

    /**
     * Membership Role Enum
     */
    public enum MembershipRole {
        OWNER,
        ADMIN,
        MEMBER,
        GUEST
    }

    /**
     * Membership Status Enum
     */
    public enum MembershipStatus {
        ACTIVE,
        PENDING,
        BLOCKED
    }

}
