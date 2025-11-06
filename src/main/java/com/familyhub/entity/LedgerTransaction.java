package com.familyhub.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Ledger Transaction Entity
 * Represents income/expense transactions
 */
@Entity
@Table(name = "ledger_transactions", indexes = {
    @Index(name = "idx_ledger_transactions_group", columnList = "group_id"),
    @Index(name = "idx_ledger_transactions_user", columnList = "user_id"),
    @Index(name = "idx_ledger_transactions_date", columnList = "date"),
    @Index(name = "idx_ledger_transactions_category", columnList = "category_id"),
    @Index(name = "idx_ledger_transactions_type", columnList = "type")
})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LedgerTransaction extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false)
    private LocalDate date;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private LedgerCategory.TransactionType type;

    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal amount;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private LedgerCategory category;

    @Column(columnDefinition = "TEXT[]")
    private String[] tags;

    @Column(columnDefinition = "TEXT")
    private String memo;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "receipt_file_id")
    private Media receiptFile;

    @Column(name = "is_recurring")
    @Builder.Default
    private Boolean isRecurring = false;

    @Column(name = "recurrence_rule", columnDefinition = "TEXT")
    private String recurrenceRule;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    @Builder.Default
    private TransactionStatus status = TransactionStatus.ACTIVE;

    /**
     * Transaction Status Enum
     */
    public enum TransactionStatus {
        ACTIVE,
        DELETED
    }

}
