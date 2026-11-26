package com.rentease.dao;

import java.sql.Timestamp;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import com.rentease.model.Message;

@Repository
public class MessageDao {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	public int sendMessage(Message m) {
		String sql = "INSERT INTO messages (conversation_id, sender_id, receiver_id, property_id, message) "
				+ "VALUES (?, ?, ?, ?, ?)";
		return jdbcTemplate.update(sql, m.getConversationId(), m.getSenderId(), m.getReceiverId(),
				m.getPropertyId(), m.getMessage());
	}

	// oldest message first
	public List<Message> getMessages(int conversationId) {
		String sql = "SELECT * FROM messages WHERE conversation_id = ? ORDER BY sent_at ASC, message_id ASC";
		return jdbcTemplate.query(sql, (rs, rowNum) -> {
			Message m = new Message();
			m.setMessageId(rs.getInt("message_id"));
			m.setConversationId(rs.getInt("conversation_id"));
			m.setSenderId(rs.getInt("sender_id"));
			m.setReceiverId(rs.getInt("receiver_id"));
			m.setPropertyId(rs.getInt("property_id"));
			m.setMessage(rs.getString("message"));
			Timestamp t = rs.getTimestamp("sent_at");
			if (t != null) {
				m.setSentAt(t.toLocalDateTime());
			}
			m.setRead(rs.getBoolean("is_read"));
			return m;
		}, conversationId);
	}

	// total unread messages of a user (for dashboard)
	public int countUnread(int userId) {
		String sql = "SELECT COUNT(*) FROM messages WHERE receiver_id = ? AND is_read = FALSE";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, userId);
		return count == null ? 0 : count;
	}

	public int markMessagesAsRead(int conversationId, int receiverId) {
		String sql = "UPDATE messages SET is_read = TRUE WHERE conversation_id = ? AND receiver_id = ?";
		return jdbcTemplate.update(sql, conversationId, receiverId);
	}

}
