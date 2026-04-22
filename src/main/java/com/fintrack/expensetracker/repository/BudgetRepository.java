package com.fintrack.expensetracker.repository;

import com.fintrack.expensetracker.entity.Budget;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface BudgetRepository extends JpaRepository<Budget, UUID> {

    List<Budget> findByUserId(UUID userId);

    Optional<Budget> findByIdAndUserId(UUID id, UUID userId);

    /** Find the active budget for a category on a given date (used by budget-check logic). */
    @Query("""
        SELECT b FROM Budget b
        WHERE b.user.id = :userId
        AND b.category.id = :categoryId
        AND b.startDate <= :date
        AND b.endDate >= :date
        """)
    Optional<Budget> findActiveBudgetForCategory(UUID userId, UUID categoryId, LocalDate date);

    /** Find all over-budget entries for a user (for alerts). */
    @Query("SELECT b FROM Budget b WHERE b.user.id = :userId AND b.spentAmount > b.limitAmount")
    List<Budget> findExceededBudgets(UUID userId);
}
