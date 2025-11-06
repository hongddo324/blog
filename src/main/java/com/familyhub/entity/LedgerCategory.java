package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

/**
 * Ledger Category Entity
 * Represents expense/income categories
 */
@Entity
@Table(name = "ledger_categories", indexes = {
    @Index(name = "idx_ledger_categories_group", columnList = "group_id"),
    @Index(name = "idx_ledger_categories_parent", columnList = "parent_id"),
    @Index(name = "idx_ledger_categories_type", columnList = "type")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LedgerCategory extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private LedgerCategory parent;

    @Column(nullable = false, length = 100)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TransactionType type;

    @Column(length = 50)
    private String icon;

    @Column(length = 7)
    private String color;

    @Column(name = "display_order")
    @Builder.Default
    private Integer displayOrder = 0;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private CategoryStatus status = CategoryStatus.ACTIVE;

    /**
     * Transaction Type Enum
     */
    public enum TransactionType {
        INCOME,
        EXPENSE,
        TRANSFER
    }

    /**
     * Category Status Enum
     */
    public enum CategoryStatus {
        ACTIVE,
        ARCHIVED
    }

}
