package com.rentease.dao;

import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.rentease.model.LeaseAgreement;

@Repository
public class LeaseAgreementDAO {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	private class LeaseMapper implements RowMapper<LeaseAgreement> {

		@Override
		public LeaseAgreement mapRow(ResultSet rs, int rowNum) throws SQLException {
			LeaseAgreement l = new LeaseAgreement();
			l.setLeaseId(rs.getInt("lease_id"));
			l.setBookingId(rs.getInt("booking_id"));
			l.setPropertyId(rs.getInt("property_id"));
			l.setRenterId(rs.getInt("renter_id"));
			l.setOwnerId(rs.getInt("owner_id"));
			l.setAgreementNumber(rs.getString("agreement_number"));
			l.setPropertyTitle(rs.getString("title"));
			l.setPropertyLocation(rs.getString("location"));
			l.setOwnerName(rs.getString("full_name"));
			l.setOwnerPhone(rs.getString("phone"));

			Date start = rs.getDate("lease_start_date");
			if (start != null) {
				l.setLeaseStartDate(start.toLocalDate());
			}
			Date end = rs.getDate("lease_end_date");
			if (end != null) {
				l.setLeaseEndDate(end.toLocalDate());
			}
			l.setMonthlyRent(rs.getDouble("monthly_rent"));
			l.setSecurityDeposit(rs.getDouble("security_deposit"));
			l.setAgreementStatus(rs.getString("agreement_status"));
			l.setTerms(rs.getString("terms"));
			return l;
		}
	}

	// renter sees owner details
	public List<LeaseAgreement> getLeasesByRenter(int renterId) {
		String sql = "SELECT l.*, p.title, p.location, u.full_name, u.phone "
				+ "FROM lease_agreements l "
				+ "INNER JOIN properties p ON l.property_id = p.property_id "
				+ "INNER JOIN users u ON l.owner_id = u.user_id "
				+ "WHERE l.renter_id = ? ORDER BY l.created_at DESC";
		return jdbcTemplate.query(sql, new LeaseMapper(), renterId);
	}

	// owner sees renter details
	public List<LeaseAgreement> getLeasesByOwner(int ownerId) {
		String sql = "SELECT l.*, p.title, p.location, u.full_name, u.phone "
				+ "FROM lease_agreements l "
				+ "INNER JOIN properties p ON l.property_id = p.property_id "
				+ "INNER JOIN users u ON l.renter_id = u.user_id "
				+ "WHERE l.owner_id = ? ORDER BY l.created_at DESC";
		return jdbcTemplate.query(sql, new LeaseMapper(), ownerId);
	}

	// single lease (ownerName / ownerPhone has renter details here)
	public LeaseAgreement findLeaseById(int leaseId) {
		String sql = "SELECT l.*, p.title, p.location, u.full_name, u.phone "
				+ "FROM lease_agreements l "
				+ "INNER JOIN properties p ON l.property_id = p.property_id "
				+ "INNER JOIN users u ON l.renter_id = u.user_id "
				+ "WHERE l.lease_id = ?";
		List<LeaseAgreement> list = jdbcTemplate.query(sql, new LeaseMapper(), leaseId);
		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	public int createLease(LeaseAgreement l) {
		String sql = "INSERT INTO lease_agreements (booking_id, property_id, renter_id, owner_id, agreement_number, "
				+ "lease_start_date, lease_end_date, monthly_rent, security_deposit, agreement_status, terms) "
				+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?)";
		return jdbcTemplate.update(sql, l.getBookingId(), l.getPropertyId(), l.getRenterId(), l.getOwnerId(),
				l.getAgreementNumber(), Date.valueOf(l.getLeaseStartDate()), Date.valueOf(l.getLeaseEndDate()),
				l.getMonthlyRent(), l.getSecurityDeposit(), l.getTerms());
	}

	public int updateStatus(int leaseId, String status) {
		String sql = "UPDATE lease_agreements SET agreement_status = ? WHERE lease_id = ?";
		return jdbcTemplate.update(sql, status, leaseId);
	}

	// renter can accept (ACTIVE) or decline (REJECTED) only a pending lease of his own
	public int updateStatusByRenter(int leaseId, int renterId, String status) {
		String sql = "UPDATE lease_agreements SET agreement_status = ? "
				+ "WHERE lease_id = ? AND renter_id = ? AND agreement_status = 'PENDING'";
		return jdbcTemplate.update(sql, status, leaseId, renterId);
	}

	public int countByRenterAndStatus(int renterId, String status) {
		String sql = "SELECT COUNT(*) FROM lease_agreements WHERE renter_id = ? AND agreement_status = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, renterId, status);
		return count == null ? 0 : count;
	}

	public int countByOwnerAndStatus(int ownerId, String status) {
		String sql = "SELECT COUNT(*) FROM lease_agreements WHERE owner_id = ? AND agreement_status = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, ownerId, status);
		return count == null ? 0 : count;
	}

	public int countAll() {
		Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM lease_agreements", Integer.class);
		return count == null ? 0 : count;
	}

}
