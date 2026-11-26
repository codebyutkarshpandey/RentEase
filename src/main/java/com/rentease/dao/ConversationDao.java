package com.rentease.dao;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.rentease.model.Conversation;

@Repository
public class ConversationDao {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	// maps only the columns of conversations table
	private class ConversationMapper implements RowMapper<Conversation> {

		@Override
		public Conversation mapRow(ResultSet rs, int rowNum) throws SQLException {
			Conversation c = new Conversation();
			c.setConversationId(rs.getInt("conversation_id"));
			c.setRenterId(rs.getInt("renter_id"));
			c.setOwnerId(rs.getInt("owner_id"));
			c.setPropertyId(rs.getInt("property_id"));
			Timestamp created = rs.getTimestamp("created_at");
			if (created != null) {
				c.setCreatedAt(created.toLocalDateTime());
			}
			Timestamp last = rs.getTimestamp("last_message_at");
			if (last != null) {
				c.setLastMessageAt(last.toLocalDateTime());
			}
			return c;
		}
	}

	// returns null when there is no conversation yet
	public Conversation findConversation(int renterId, int ownerId, int propertyId) {
		String sql = "SELECT * FROM conversations WHERE renter_id = ? AND owner_id = ? AND property_id = ?";
		List<Conversation> list = jdbcTemplate.query(sql, new ConversationMapper(), renterId, ownerId, propertyId);

		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	public Conversation findById(int conversationId) {
		String sql = "SELECT * FROM conversations WHERE conversation_id = ?";
		List<Conversation> list = jdbcTemplate.query(sql, new ConversationMapper(), conversationId);

		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	// creates new conversation and returns its id
	public int createConversation(int renterId, int ownerId, int propertyId) {
		String sql = "INSERT INTO conversations (renter_id, owner_id, property_id) VALUES (?, ?, ?)";
		jdbcTemplate.update(sql, renterId, ownerId, propertyId);
		Integer id = jdbcTemplate.queryForObject("SELECT LAST_INSERT_ID()", Integer.class);
		return id == null ? 0 : id;
	}

	public int updateLastMessage(int conversationId) {
		String sql = "UPDATE conversations SET last_message_at = NOW() WHERE conversation_id = ?";
		return jdbcTemplate.update(sql, conversationId);
	}

	// list for the messages page. Only conversations which have at least one message are shown.
	// isOwner = true  -> otherName is the renter's name
	// isOwner = false -> otherName is the owner's name
	public List<Conversation> getConversationsForUser(int userId, boolean isOwner) {
		String whereColumn = "c.renter_id";
		String otherNameColumn = "ou.full_name";
		if (isOwner) {
			whereColumn = "c.owner_id";
			otherNameColumn = "ru.full_name";
		}

		String sql = "SELECT c.*, p.title, " + otherNameColumn + " AS other_name, "
				+ "(SELECT COUNT(*) FROM messages m WHERE m.conversation_id = c.conversation_id "
				+ "AND m.receiver_id = ? AND m.is_read = FALSE) AS unread, "
				+ "(SELECT m2.message FROM messages m2 WHERE m2.conversation_id = c.conversation_id "
				+ "ORDER BY m2.sent_at DESC, m2.message_id DESC LIMIT 1) AS last_msg "
				+ "FROM conversations c "
				+ "INNER JOIN properties p ON c.property_id = p.property_id "
				+ "INNER JOIN users ru ON c.renter_id = ru.user_id "
				+ "INNER JOIN users ou ON c.owner_id = ou.user_id "
				+ "WHERE " + whereColumn + " = ? AND c.last_message_at IS NOT NULL "
				+ "ORDER BY c.last_message_at DESC";

		return jdbcTemplate.query(sql, (rs, rowNum) -> {
			Conversation c = new ConversationMapper().mapRow(rs, rowNum);
			c.setPropertyTitle(rs.getString("title"));
			c.setOtherName(rs.getString("other_name"));
			c.setUnreadCount(rs.getInt("unread"));
			c.setLastMessageText(rs.getString("last_msg"));
			return c;
		}, userId, userId);
	}

}
