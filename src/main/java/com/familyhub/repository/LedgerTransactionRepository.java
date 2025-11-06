package com.familyhub.repository;

import com.familyhub.entity.LedgerTransaction;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

/**
 * Ledger Transaction Repository
 */
@Repository
public interface LedgerTransactionRepository extends JpaRepository<LedgerTransaction, Long> {

    /**
     * Find transactions by group and date range
     */
    @Query("SELECT t FROM LedgerTransaction t " +
           "WHERE t.group.id = :groupId " +
           "AND t.date BETWEEN :startDate AND :endDate " +
           "AND t.status = 'ACTIVE' " +
           "ORDER BY t.date DESC")
    List<LedgerTransaction> findByGroupIdAndDateBetween(
        @Param("groupId") Long groupId,
        @Param("startDate") LocalDate startDate,
        @Param("endDate") LocalDate endDate
    );

    /**
     * Find transactions by group with pagination
     */
    Page<LedgerTransaction> findByGroupIdAndStatus(Long groupId, LedgerTransaction.TransactionStatus status, Pageable pageable);

    /**
     * Find transactions by category
     */
    List<LedgerTransaction> findByCategoryIdAndStatus(Long categoryId, LedgerTransaction.TransactionStatus status);

    /**
     * Calculate total amount by group and type for date range
     */
    @Query("SELECT COALESCE(SUM(t.amount), 0) FROM LedgerTransaction t " +
           "WHERE t.group.id = :groupId " +
           "AND t.type = :type " +
           "AND t.date BETWEEN :startDate AND :endDate " +
           "AND t.status = 'ACTIVE'")
    BigDecimal calculateTotalByGroupAndTypeAndDateRange(
        @Param("groupId") Long groupId,
        @Param("type") com.familyhub.entity.LedgerCategory.TransactionType type,
        @Param("startDate") LocalDate startDate,
        @Param("endDate") LocalDate endDate
    );

}
