package com.rentease.dao;

import java.sql.Date;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.rentease.model.Property;

@Repository
public class PropertyDAO {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	// row mapper used by all the queries of this class
	private RowMapper<Property> propertyMapper = (rs, rowNum) -> {
		Property p = new Property();
		p.setPropertyId(rs.getInt("property_id"));
		p.setOwnerId(rs.getInt("owner_id"));
		p.setTitle(rs.getString("title"));
		p.setDescription(rs.getString("description"));
		p.setPropertyType(rs.getString("property_type"));
		p.setLocation(rs.getString("location"));
		p.setCity(rs.getString("city"));
		p.setState(rs.getString("state"));
		p.setMonthlyRent(rs.getDouble("monthly_rent"));
		p.setSecurityDeposit(rs.getDouble("security_deposit"));
		p.setRentalType(rs.getString("rental_type"));
		p.setBedrooms(rs.getInt("bedrooms"));
		p.setBathrooms(rs.getInt("bathrooms"));
		p.setArea(rs.getInt("area"));
		p.setFurnishedStatus(rs.getString("furnished_status"));
		Date d = rs.getDate("available_from");
		if (d != null) {
			p.setAvailableFrom(d.toLocalDate());
		}
		p.setImageUrl(rs.getString("image_url"));
		p.setStatus(rs.getString("status"));
		return p;
	};

	public int addProperty(Property p) {
		String sql = "INSERT INTO properties (owner_id, title, description, property_type, location, city, state, "
				+ "monthly_rent, security_deposit, rental_type, bedrooms, bathrooms, area, furnished_status, "
				+ "available_from, image_url, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
		return jdbcTemplate.update(sql, p.getOwnerId(), p.getTitle(), p.getDescription(), p.getPropertyType(),
				p.getLocation(), p.getCity(), p.getState(), p.getMonthlyRent(), p.getSecurityDeposit(),
				p.getRentalType(), p.getBedrooms(), p.getBathrooms(), p.getArea(), p.getFurnishedStatus(),
				Date.valueOf(p.getAvailableFrom()), p.getImageUrl(), p.getStatus());
	}

	public Property getPropertyById(int propertyId) {
		String sql = "SELECT * FROM properties WHERE property_id = ?";
		List<Property> list = jdbcTemplate.query(sql, propertyMapper, propertyId);
		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	public List<Property> getAllAvailableProperties() {
		String sql = "SELECT * FROM properties WHERE UPPER(status) = 'AVAILABLE' ORDER BY created_at DESC";
		return jdbcTemplate.query(sql, propertyMapper);
	}

	public List<Property> getPropertiesByType(String type) {
		String sql = "SELECT * FROM properties WHERE UPPER(status) = 'AVAILABLE' "
				+ "AND LOWER(property_type) = LOWER(?) ORDER BY created_at DESC";
		return jdbcTemplate.query(sql, propertyMapper, type);
	}

	public List<Property> getPropertiesByOwner(int ownerId) {
		String sql = "SELECT * FROM properties WHERE owner_id = ? ORDER BY created_at DESC";
		return jdbcTemplate.query(sql, propertyMapper, ownerId);
	}

	public int updateStatus(int propertyId, String status) {
		String sql = "UPDATE properties SET status = ? WHERE property_id = ?";
		return jdbcTemplate.update(sql, status, propertyId);
	}

	// all properties with owner name, used in admin page
	public List<Property> getAllProperties() {
		String sql = "SELECT p.*, u.full_name AS owner_name FROM properties p "
				+ "INNER JOIN users u ON p.owner_id = u.user_id ORDER BY p.created_at DESC";
		return jdbcTemplate.query(sql, (rs, rowNum) -> {
			Property p = propertyMapper.mapRow(rs, rowNum);
			p.setOwnerName(rs.getString("owner_name"));
			return p;
		});
	}

	public int countAll() {
		Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM properties", Integer.class);
		return count == null ? 0 : count;
	}

}
