-- ====================================
-- FamilyHub Database Schema
-- PostgreSQL 15+
-- ====================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ====================================
-- 1. Users Table
-- ====================================
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    avatar_url TEXT,
    mfa_enabled BOOLEAN DEFAULT FALSE,
    mfa_secret VARCHAR(255),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'deleted')),
    email_verified BOOLEAN DEFAULT FALSE,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);

-- ====================================
-- 2. Groups Table
-- ====================================
CREATE TABLE groups (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    kind VARCHAR(20) NOT NULL CHECK (kind IN ('nuclear', 'wife_family', 'parent_family')),
    description TEXT,
    avatar_url TEXT,
    owner_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    settings JSONB DEFAULT '{}'::jsonb,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'archived', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_groups_owner ON groups(owner_id);
CREATE INDEX idx_groups_kind ON groups(kind);
CREATE INDEX idx_groups_status ON groups(status);

-- ====================================
-- 3. Memberships Table (User-Group Many-to-Many)
-- ====================================
CREATE TABLE memberships (
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('owner', 'admin', 'member', 'guest')),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'pending', 'blocked')),
    joined_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, group_id)
);

CREATE INDEX idx_memberships_user ON memberships(user_id);
CREATE INDEX idx_memberships_group ON memberships(group_id);
CREATE INDEX idx_memberships_role ON memberships(role);

-- ====================================
-- 4. Permissions Table (Optional - for fine-grained permissions)
-- ====================================
CREATE TABLE permissions (
    id BIGSERIAL PRIMARY KEY,
    role VARCHAR(20) NOT NULL,
    resource VARCHAR(50) NOT NULL,
    action VARCHAR(50) NOT NULL,
    allowed BOOLEAN DEFAULT TRUE,
    UNIQUE(role, resource, action)
);

-- Seed basic permissions
INSERT INTO permissions (role, resource, action, allowed) VALUES
('owner', 'post', 'create', TRUE),
('owner', 'post', 'update', TRUE),
('owner', 'post', 'delete', TRUE),
('admin', 'post', 'create', TRUE),
('admin', 'post', 'update', TRUE),
('admin', 'post', 'delete', TRUE),
('member', 'post', 'create', TRUE),
('member', 'post', 'update_own', TRUE),
('member', 'post', 'delete_own', TRUE),
('guest', 'post', 'view', TRUE);

-- ====================================
-- 5. Posts Table
-- ====================================
CREATE TABLE posts (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    author_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT,
    location VARCHAR(255),
    mood VARCHAR(50),
    activity VARCHAR(50),
    visibility VARCHAR(20) DEFAULT 'group' CHECK (visibility IN ('group', 'nuclear', 'specific', 'private')),
    comments_enabled BOOLEAN DEFAULT TRUE,
    download_enabled BOOLEAN DEFAULT TRUE,
    is_pinned BOOLEAN DEFAULT FALSE,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'hidden', 'deleted', 'reported')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_posts_group ON posts(group_id);
CREATE INDEX idx_posts_author ON posts(author_id);
CREATE INDEX idx_posts_created ON posts(created_at DESC);
CREATE INDEX idx_posts_status ON posts(status);

-- ====================================
-- 6. Media Table
-- ====================================
CREATE TABLE media (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT REFERENCES posts(id) ON DELETE CASCADE,
    album_id BIGINT, -- Reference will be added later
    uploader_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('image', 'video', 'file')),
    file_path TEXT NOT NULL,
    thumbnail_path TEXT,
    original_filename VARCHAR(255),
    mime_type VARCHAR(100),
    file_size BIGINT,
    file_hash VARCHAR(64), -- For deduplication
    width INTEGER,
    height INTEGER,
    duration INTEGER, -- For videos (in seconds)
    exif_data JSONB,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'processing', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_media_post ON media(post_id);
CREATE INDEX idx_media_album ON media(album_id);
CREATE INDEX idx_media_uploader ON media(uploader_id);
CREATE INDEX idx_media_hash ON media(file_hash);
CREATE INDEX idx_media_type ON media(type);

-- ====================================
-- 7. Comments Table
-- ====================================
CREATE TABLE comments (
    id BIGSERIAL PRIMARY KEY,
    entity_type VARCHAR(20) NOT NULL CHECK (entity_type IN ('post', 'event', 'album')),
    entity_id BIGINT NOT NULL,
    author_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parent_id BIGINT REFERENCES comments(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'hidden', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_comments_entity ON comments(entity_type, entity_id);
CREATE INDEX idx_comments_author ON comments(author_id);
CREATE INDEX idx_comments_parent ON comments(parent_id);
CREATE INDEX idx_comments_created ON comments(created_at DESC);

-- ====================================
-- 8. Reactions Table
-- ====================================
CREATE TABLE reactions (
    id BIGSERIAL PRIMARY KEY,
    entity_type VARCHAR(20) NOT NULL CHECK (entity_type IN ('post', 'comment')),
    entity_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    emoji VARCHAR(10) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(entity_type, entity_id, user_id, emoji)
);

CREATE INDEX idx_reactions_entity ON reactions(entity_type, entity_id);
CREATE INDEX idx_reactions_user ON reactions(user_id);

-- ====================================
-- 9. Post Tags Table
-- ====================================
CREATE TABLE post_tags (
    post_id BIGINT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    tag VARCHAR(50) NOT NULL,
    PRIMARY KEY (post_id, tag)
);

CREATE INDEX idx_post_tags_tag ON post_tags(tag);

-- ====================================
-- 10. Post Mentions Table
-- ====================================
CREATE TABLE post_mentions (
    post_id BIGINT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (post_id, user_id)
);

CREATE INDEX idx_post_mentions_user ON post_mentions(user_id);

-- ====================================
-- 11. Albums Table
-- ====================================
CREATE TABLE albums (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    creator_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    cover_media_id BIGINT,
    visibility VARCHAR(20) DEFAULT 'group' CHECK (visibility IN ('group', 'nuclear', 'specific', 'private')),
    sort_order VARCHAR(20) DEFAULT 'date_desc' CHECK (sort_order IN ('date_asc', 'date_desc', 'uploader', 'manual')),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'archived', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_albums_group ON albums(group_id);
CREATE INDEX idx_albums_creator ON albums(creator_id);
CREATE INDEX idx_albums_status ON albums(status);

-- Add foreign key to media table
ALTER TABLE media ADD CONSTRAINT fk_media_album FOREIGN KEY (album_id) REFERENCES albums(id) ON DELETE CASCADE;

-- ====================================
-- 12. Ledger Categories Table
-- ====================================
CREATE TABLE ledger_categories (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    parent_id BIGINT REFERENCES ledger_categories(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense', 'transfer')),
    icon VARCHAR(50),
    color VARCHAR(7), -- Hex color code
    display_order INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'archived')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_ledger_categories_group ON ledger_categories(group_id);
CREATE INDEX idx_ledger_categories_parent ON ledger_categories(parent_id);
CREATE INDEX idx_ledger_categories_type ON ledger_categories(type);

-- ====================================
-- 13. Ledger Transactions Table
-- ====================================
CREATE TABLE ledger_transactions (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense', 'transfer')),
    amount DECIMAL(15, 2) NOT NULL,
    category_id BIGINT REFERENCES ledger_categories(id) ON DELETE SET NULL,
    tags TEXT[], -- Array of tags
    memo TEXT,
    receipt_file_id BIGINT REFERENCES media(id) ON DELETE SET NULL,
    is_recurring BOOLEAN DEFAULT FALSE,
    recurrence_rule TEXT, -- For recurring transactions
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_ledger_transactions_group ON ledger_transactions(group_id);
CREATE INDEX idx_ledger_transactions_user ON ledger_transactions(user_id);
CREATE INDEX idx_ledger_transactions_date ON ledger_transactions(date DESC);
CREATE INDEX idx_ledger_transactions_category ON ledger_transactions(category_id);
CREATE INDEX idx_ledger_transactions_type ON ledger_transactions(type);
CREATE INDEX idx_ledger_transactions_tags ON ledger_transactions USING GIN(tags);

-- ====================================
-- 14. Budgets Table
-- ====================================
CREATE TABLE budgets (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    category_id BIGINT REFERENCES ledger_categories(id) ON DELETE CASCADE,
    month VARCHAR(7) NOT NULL, -- Format: YYYY-MM
    amount DECIMAL(15, 2) NOT NULL,
    alert_threshold INTEGER DEFAULT 80, -- Percentage (0-100)
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(group_id, category_id, month)
);

CREATE INDEX idx_budgets_group ON budgets(group_id);
CREATE INDEX idx_budgets_category ON budgets(category_id);
CREATE INDEX idx_budgets_month ON budgets(month);

-- ====================================
-- 15. Asset Accounts Table
-- ====================================
CREATE TABLE asset_accounts (
    id BIGSERIAL PRIMARY KEY,
    owner_user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    owner_group_id BIGINT REFERENCES groups(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('cash', 'savings', 'stock', 'fund', 'bond', 'real_estate', 'other')),
    name VARCHAR(255) NOT NULL,
    institution VARCHAR(255),
    account_number VARCHAR(100),
    currency VARCHAR(3) DEFAULT 'KRW',
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'closed')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CHECK ((owner_user_id IS NOT NULL) OR (owner_group_id IS NOT NULL))
);

CREATE INDEX idx_asset_accounts_user ON asset_accounts(owner_user_id);
CREATE INDEX idx_asset_accounts_group ON asset_accounts(owner_group_id);
CREATE INDEX idx_asset_accounts_type ON asset_accounts(type);

-- ====================================
-- 16. Holdings Table
-- ====================================
CREATE TABLE holdings (
    id BIGSERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL REFERENCES asset_accounts(id) ON DELETE CASCADE,
    symbol VARCHAR(20), -- Stock symbol or code
    name VARCHAR(255) NOT NULL,
    quantity DECIMAL(15, 4) NOT NULL,
    purchase_price DECIMAL(15, 2) NOT NULL,
    purchase_date DATE NOT NULL,
    current_price DECIMAL(15, 2),
    last_updated_at TIMESTAMPTZ,
    memo TEXT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'sold', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_holdings_account ON holdings(account_id);
CREATE INDEX idx_holdings_symbol ON holdings(symbol);
CREATE INDEX idx_holdings_status ON holdings(status);

-- ====================================
-- 17. Price Snapshots Table (v2 - for automatic price updates)
-- ====================================
CREATE TABLE price_snapshots (
    id BIGSERIAL PRIMARY KEY,
    symbol VARCHAR(20) NOT NULL,
    date DATE NOT NULL,
    open_price DECIMAL(15, 2),
    close_price DECIMAL(15, 2) NOT NULL,
    high_price DECIMAL(15, 2),
    low_price DECIMAL(15, 2),
    volume BIGINT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(symbol, date)
);

CREATE INDEX idx_price_snapshots_symbol ON price_snapshots(symbol);
CREATE INDEX idx_price_snapshots_date ON price_snapshots(date DESC);

-- ====================================
-- 18. Calendar Events Table
-- ====================================
CREATE TABLE calendar_events (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    author_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    location VARCHAR(255),
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    is_all_day BOOLEAN DEFAULT FALSE,
    recurrence_rule TEXT, -- iCal RRULE format
    visibility VARCHAR(20) DEFAULT 'group' CHECK (visibility IN ('group', 'nuclear', 'specific', 'private')),
    reminder_minutes INTEGER, -- Minutes before event
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_calendar_events_group ON calendar_events(group_id);
CREATE INDEX idx_calendar_events_author ON calendar_events(author_id);
CREATE INDEX idx_calendar_events_start ON calendar_events(start_time);
CREATE INDEX idx_calendar_events_end ON calendar_events(end_time);
CREATE INDEX idx_calendar_events_status ON calendar_events(status);

-- ====================================
-- 19. Event Attendees Table
-- ====================================
CREATE TABLE event_attendees (
    event_id BIGINT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined', 'maybe')),
    responded_at TIMESTAMPTZ,
    PRIMARY KEY (event_id, user_id)
);

CREATE INDEX idx_event_attendees_event ON event_attendees(event_id);
CREATE INDEX idx_event_attendees_user ON event_attendees(user_id);
CREATE INDEX idx_event_attendees_status ON event_attendees(status);

-- ====================================
-- 20. Event Checklists Table
-- ====================================
CREATE TABLE event_checklists (
    id BIGSERIAL PRIMARY KEY,
    event_id BIGINT NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    completed_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    completed_at TIMESTAMPTZ,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_event_checklists_event ON event_checklists(event_id);

-- ====================================
-- 21. Notifications Table
-- ====================================
CREATE TABLE notifications (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    payload JSONB DEFAULT '{}'::jsonb,
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMPTZ,
    link_url TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_type ON notifications(type);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created ON notifications(created_at DESC);

-- ====================================
-- 22. Audit Logs Table
-- ====================================
CREATE TABLE audit_logs (
    id BIGSERIAL PRIMARY KEY,
    actor_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id BIGINT,
    changes JSONB, -- Before/After diff
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_actor ON audit_logs(actor_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);

-- ====================================
-- 23. Files Table (Generic file storage metadata)
-- ====================================
CREATE TABLE files (
    id BIGSERIAL PRIMARY KEY,
    owner_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    group_id BIGINT REFERENCES groups(id) ON DELETE CASCADE,
    file_path TEXT NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    file_size BIGINT NOT NULL,
    file_hash VARCHAR(64) NOT NULL,
    access_scope VARCHAR(20) DEFAULT 'private' CHECK (access_scope IN ('private', 'group', 'public')),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'deleted')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_files_owner ON files(owner_id);
CREATE INDEX idx_files_group ON files(group_id);
CREATE INDEX idx_files_hash ON files(file_hash);

-- ====================================
-- 24. Refresh Tokens Table
-- ====================================
CREATE TABLE refresh_tokens (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token VARCHAR(500) UNIQUE NOT NULL,
    device_info TEXT,
    ip_address INET,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMPTZ
);

CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);
CREATE INDEX idx_refresh_tokens_expires ON refresh_tokens(expires_at);

-- ====================================
-- 25. Invite Tokens Table
-- ====================================
CREATE TABLE invite_tokens (
    id BIGSERIAL PRIMARY KEY,
    group_id BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    token VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255),
    role VARCHAR(20) NOT NULL CHECK (role IN ('admin', 'member', 'guest')),
    message TEXT,
    created_by BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    max_uses INTEGER DEFAULT 1,
    used_count INTEGER DEFAULT 0,
    expires_at TIMESTAMPTZ,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'expired', 'revoked')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_invite_tokens_group ON invite_tokens(group_id);
CREATE INDEX idx_invite_tokens_token ON invite_tokens(token);
CREATE INDEX idx_invite_tokens_status ON invite_tokens(status);

-- ====================================
-- Triggers for updated_at
-- ====================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_groups_updated_at BEFORE UPDATE ON groups
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_memberships_updated_at BEFORE UPDATE ON memberships
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_posts_updated_at BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_media_updated_at BEFORE UPDATE ON media
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_comments_updated_at BEFORE UPDATE ON comments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_albums_updated_at BEFORE UPDATE ON albums
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ledger_categories_updated_at BEFORE UPDATE ON ledger_categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ledger_transactions_updated_at BEFORE UPDATE ON ledger_transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_budgets_updated_at BEFORE UPDATE ON budgets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_asset_accounts_updated_at BEFORE UPDATE ON asset_accounts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_holdings_updated_at BEFORE UPDATE ON holdings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_calendar_events_updated_at BEFORE UPDATE ON calendar_events
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_files_updated_at BEFORE UPDATE ON files
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ====================================
-- Sample Data (Optional - for testing)
-- ====================================

-- Sample user
INSERT INTO users (email, password_hash, name, email_verified) VALUES
('admin@familyhub.com', '$2a$10$dummyhash', '관리자', TRUE);

-- Sample ledger categories
INSERT INTO ledger_categories (group_id, name, type, display_order) VALUES
(1, '식비', 'expense', 1),
(1, '교통비', 'expense', 2),
(1, '고정비', 'expense', 3),
(1, '급여', 'income', 1),
(1, '기타수입', 'income', 2);

-- Sub-categories for 식비
INSERT INTO ledger_categories (group_id, parent_id, name, type, display_order) VALUES
(1, 1, '외식', 'expense', 1),
(1, 1, '장보기', 'expense', 2);

-- ====================================
-- Views for common queries
-- ====================================

-- View: Group members with role
CREATE VIEW v_group_members AS
SELECT
    g.id AS group_id,
    g.name AS group_name,
    u.id AS user_id,
    u.name AS user_name,
    u.email AS user_email,
    m.role,
    m.status,
    m.joined_at
FROM groups g
INNER JOIN memberships m ON g.id = m.group_id
INNER JOIN users u ON m.user_id = u.id
WHERE g.status = 'active' AND m.status = 'active';

-- View: Post with author info
CREATE VIEW v_posts_with_author AS
SELECT
    p.id,
    p.group_id,
    p.author_id,
    u.name AS author_name,
    u.avatar_url AS author_avatar,
    p.content,
    p.location,
    p.visibility,
    p.comments_enabled,
    p.is_pinned,
    p.status,
    p.created_at,
    p.updated_at,
    (SELECT COUNT(*) FROM comments c WHERE c.entity_type = 'post' AND c.entity_id = p.id AND c.status = 'active') AS comment_count,
    (SELECT COUNT(*) FROM reactions r WHERE r.entity_type = 'post' AND r.entity_id = p.id) AS reaction_count,
    (SELECT COUNT(*) FROM media m WHERE m.post_id = p.id AND m.status = 'active') AS media_count
FROM posts p
INNER JOIN users u ON p.author_id = u.id
WHERE p.status = 'active';

-- View: Monthly ledger summary
CREATE VIEW v_monthly_ledger_summary AS
SELECT
    group_id,
    TO_CHAR(date, 'YYYY-MM') AS month,
    type,
    SUM(amount) AS total_amount,
    COUNT(*) AS transaction_count
FROM ledger_transactions
WHERE status = 'active'
GROUP BY group_id, TO_CHAR(date, 'YYYY-MM'), type;

-- ====================================
-- End of Schema
-- ====================================
