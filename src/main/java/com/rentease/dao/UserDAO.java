package com.rentease.dao;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import com.rentease.model.User;

@Repository
public class UserDAO {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	// check if email is already used
	public boolean emailExists(String email) {
		String sql = "SELECT COUNT(*) FROM users WHERE LOWER(email) = LOWER(?)";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, email);
		return count != null && count > 0;
	}

	public int registerUser(User user) {
		String sql = "INSERT INTO users (full_name, email, password, phone, role) VALUES (?, ?, ?, ?, ?)";
		return jdbcTemplate.update(sql, user.getFullName(), user.getEmail(), user.getPassword(), user.getPhone(),
				user.getRole());
	}

	// returns null if email or password is wrong
	public User loginUser(String email, String password) {
		String sql = "SELECT user_id, full_name, email, password, phone, role FROM users "
				+ "WHERE LOWER(email) = LOWER(?) AND password = ?";
		try {
			return jdbcTemplate.queryForObject(sql, (rs, rowNum) -> {
				User u = new User();
				u.setUserId(rs.getInt("user_id"));
				u.setFullName(rs.getString("full_name"));
				u.setEmail(rs.getString("email"));
				u.setPassword(rs.getString("password"));
				u.setPhone(rs.getString("phone"));
				u.setRole(rs.getString("role"));
				return u;
			}, email, password);
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	// used in chat page to show the other person's name
	public User getUserById(int userId) {
		String sql = "SELECT user_id, full_name, email, password, phone, role FROM users WHERE user_id = ?";
		List<User> list = jdbcTemplate.query(sql, (rs, rowNum) -> {
			User u = new User();
			u.setUserId(rs.getInt("user_id"));
			u.setFullName(rs.getString("full_name"));
			u.setEmail(rs.getString("email"));
			u.setPassword(rs.getString("password"));
			u.setPhone(rs.getString("phone"));
			u.setRole(rs.getString("role"));
			return u;
		}, userId);
		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	// used in admin pages
	public List<User> getAllUsers() {
		String sql = "SELECT user_id, full_name, email, password, phone, role FROM users ORDER BY user_id DESC";
		return jdbcTemplate.query(sql, (rs, rowNum) -> {
			User u = new User();
			u.setUserId(rs.getInt("user_id"));
			u.setFullName(rs.getString("full_name"));
			u.setEmail(rs.getString("email"));
			u.setPassword(rs.getString("password"));
			u.setPhone(rs.getString("phone"));
			u.setRole(rs.getString("role"));
			return u;
		});
	}

	public int deleteUser(int userId) {
		String sql = "DELETE FROM users WHERE user_id = ? AND role <> 'ADMIN'";
		return jdbcTemplate.update(sql, userId);
	}

	public int countByRole(String role) {
		Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM users WHERE role = ?", Integer.class, role);
		return count == null ? 0 : count;
	}

	public int updateUser(User user) {
		String sql = "UPDATE users SET full_name = ?, phone = ? WHERE user_id = ?";
		return jdbcTemplate.update(sql, user.getFullName(), user.getPhone(), user.getUserId());
	}

}
