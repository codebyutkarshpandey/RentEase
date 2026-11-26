package com.rentease.dao;

import java.sql.Date;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import com.rentease.model.Property;

@Repository
public class SavedPropertyDAO {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	public boolean isPropertySaved(int userId, int propertyId) {
		String sql = "SELECT COUNT(*) FROM saved_properties WHERE renter_id = ? AND property_id = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, userId, propertyId);
		return count != null && count > 0;
	}

	public int saveProperty(int userId, int propertyId) {
		if (isPropertySaved(userId, propertyId)) {
			return 0; // already saved, nothing inserted
		}
		String sql = "INSERT INTO saved_properties (renter_id, property_id) VALUES (?, ?)";
		return jdbcTemplate.update(sql, userId, propertyId);
	}

	public int removeSavedProperty(int userId, int propertyId) {
		String sql = "DELETE FROM saved_properties WHERE renter_id = ? AND property_id = ?";
		return jdbcTemplate.update(sql, userId, propertyId);
	}

	public List<Property> getSavedProperties(int userId) {
		String sql = "SELECT p.* FROM properties p INNER JOIN saved_properties s ON p.property_id = s.property_id "
				+ "WHERE s.renter_id = ? ORDER BY s.saved_at DESC";
		return jdbcTemplate.query(sql, (rs, rowNum) -> {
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
		}, userId);
	}

	public int getSavedPropertyCount(int userId) {
		String sql = "SELECT COUNT(*) FROM saved_properties WHERE renter_id = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, userId);
		return count == null ? 0 : count;
	}

}
