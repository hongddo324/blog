package com.familyhub.repository;

import com.familyhub.entity.Post;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * Post Repository
 */
@Repository
public interface PostRepository extends JpaRepository<Post, Long> {

    /**
     * Find posts by group with pagination
     */
    @Query("SELECT p FROM Post p " +
           "WHERE p.group.id = :groupId AND p.status = 'ACTIVE' " +
           "ORDER BY p.isPinned DESC, p.createdAt DESC")
    Page<Post> findByGroupIdAndStatusActive(@Param("groupId") Long groupId, Pageable pageable);

    /**
     * Find post with author
     */
    @Query("SELECT p FROM Post p LEFT JOIN FETCH p.author WHERE p.id = :postId")
    Optional<Post> findByIdWithAuthor(@Param("postId") Long postId);

    /**
     * Find post with author and media
     */
    @Query("SELECT p FROM Post p " +
           "LEFT JOIN FETCH p.author " +
           "LEFT JOIN FETCH p.mediaList " +
           "WHERE p.id = :postId")
    Optional<Post> findByIdWithAuthorAndMedia(@Param("postId") Long postId);

    /**
     * Find posts by author
     */
    Page<Post> findByAuthorIdAndStatus(Long authorId, Post.PostStatus status, Pageable pageable);

    /**
     * Count posts by group
     */
    long countByGroupIdAndStatus(Long groupId, Post.PostStatus status);

}
