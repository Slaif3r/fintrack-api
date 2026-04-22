package com.fintrack.expensetracker.repository;

import com.fintrack.expensetracker.entity.Category;
import com.fintrack.expensetracker.entity.enums.TransactionType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface CategoryRepository extends JpaRepository<Category, UUID> {

    /**
     * Returns both system categories and categories owned by the given user,
     * optionally filtered by transaction type.
     */
    @Query("""
        SELECT c FROM Category c
        WHERE (c.user IS NULL OR c.user.id = :userId)
        AND (:type IS NULL OR c.transactionType = :type)
        ORDER BY c.isSystem DESC, c.name ASC
        """)
    List<Category> findAvailableForUser(UUID userId, TransactionType type);

    boolean existsByNameAndUserId(String name, UUID userId);
}
