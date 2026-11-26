package com.rentease.dao;

import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.rentease.model.Booking;

@Repository
public class BookingDAO {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	private class BookingMapper implements RowMapper<Booking> {

		@Override
		public Booking mapRow(ResultSet rs, int rowNum) throws SQLException {
			Booking b = new Booking();
			b.setBookingId(rs.getInt("booking_id"));
			b.setPropertyId(rs.getInt("property_id"));
			b.setRenterId(rs.getInt("renter_id"));
			b.setOwnerId(rs.getInt("owner_id"));
			b.setPropertyTitle(rs.getString("title"));
			b.setPropertyLocation(rs.getString("location"));
			b.setPropertyImage(rs.getString("image_url"));
			b.setOwnerName(rs.getString("full_name"));
			b.setOwnerPhone(rs.getString("phone"));
			b.setLeaseCount(rs.getInt("lease_count"));

			// dates can be null in database so check first
			Date bookingDate = rs.getDate("booking_date");
			if (bookingDate != null) {
				b.setBookingDate(bookingDate.toLocalDate());
			}
			Date moveIn = rs.getDate("move_in_date");
			if (moveIn != null) {
				b.setMoveInDate(moveIn.toLocalDate());
			}
			Date moveOut = rs.getDate("move_out_date");
			if (moveOut != null) {
				b.setMoveOutDate(moveOut.toLocalDate());
			}
			b.setTotalAmount(rs.getDouble("total_amount"));
			b.setBookingStatus(rs.getString("booking_status"));
			return b;
		}
	}

	// for renter we need owner's name and phone
	public List<Booking> getBookingsByRenter(int renterId) {
		String sql = "SELECT b.*, p.title, p.location, p.image_url, u.full_name, u.phone, "
				+ "(SELECT COUNT(*) FROM lease_agreements l WHERE l.booking_id = b.booking_id "
				+ "AND l.agreement_status <> 'REJECTED') AS lease_count "
				+ "FROM bookings b "
				+ "INNER JOIN properties p ON b.property_id = p.property_id "
				+ "INNER JOIN users u ON b.owner_id = u.user_id "
				+ "WHERE b.renter_id = ? ORDER BY b.created_at DESC";
		return jdbcTemplate.query(sql, new BookingMapper(), renterId);
	}

	// for owner we need renter's name and phone
	// (stored in the ownerName and ownerPhone fields of Booking)
	public List<Booking> getBookingsByOwner(int ownerId) {
		String sql = "SELECT b.*, p.title, p.location, p.image_url, u.full_name, u.phone, "
				+ "(SELECT COUNT(*) FROM lease_agreements l WHERE l.booking_id = b.booking_id "
				+ "AND l.agreement_status <> 'REJECTED') AS lease_count "
				+ "FROM bookings b "
				+ "INNER JOIN properties p ON b.property_id = p.property_id "
				+ "INNER JOIN users u ON b.renter_id = u.user_id "
				+ "WHERE b.owner_id = ? ORDER BY b.created_at DESC";
		return jdbcTemplate.query(sql, new BookingMapper(), ownerId);
	}

	// single booking, ownerName / ownerPhone has the renter details (same as owner list)
	public Booking getBookingById(int bookingId) {
		String sql = "SELECT b.*, p.title, p.location, p.image_url, u.full_name, u.phone, "
				+ "(SELECT COUNT(*) FROM lease_agreements l WHERE l.booking_id = b.booking_id "
				+ "AND l.agreement_status <> 'REJECTED') AS lease_count "
				+ "FROM bookings b "
				+ "INNER JOIN properties p ON b.property_id = p.property_id "
				+ "INNER JOIN users u ON b.renter_id = u.user_id "
				+ "WHERE b.booking_id = ?";
		List<Booking> list = jdbcTemplate.query(sql, new BookingMapper(), bookingId);
		if (list.isEmpty()) {
			return null;
		}
		return list.get(0);
	}

	// all bookings for admin page, ownerName = owner, renterName = renter
	public List<Booking> getAllBookings() {
		String sql = "SELECT b.*, p.title, p.location, p.image_url, ou.full_name, ou.phone, "
				+ "ru.full_name AS renter_name, 0 AS lease_count "
				+ "FROM bookings b "
				+ "INNER JOIN properties p ON b.property_id = p.property_id "
				+ "INNER JOIN users ou ON b.owner_id = ou.user_id "
				+ "INNER JOIN users ru ON b.renter_id = ru.user_id "
				+ "ORDER BY b.created_at DESC";
		return jdbcTemplate.query(sql, (rs, rowNum) -> {
			Booking b = new BookingMapper().mapRow(rs, rowNum);
			b.setRenterName(rs.getString("renter_name"));
			return b;
		});
	}

	public int createBooking(Booking b) {
		String sql = "INSERT INTO bookings (property_id, renter_id, owner_id, booking_date, move_in_date, "
				+ "move_out_date, total_amount, booking_status) VALUES (?, ?, ?, CURDATE(), ?, ?, ?, 'PENDING')";
		return jdbcTemplate.update(sql, b.getPropertyId(), b.getRenterId(), b.getOwnerId(),
				Date.valueOf(b.getMoveInDate()), Date.valueOf(b.getMoveOutDate()), b.getTotalAmount());
	}

	// renter already has a pending or approved booking for this property
	public boolean hasOpenBooking(int renterId, int propertyId) {
		String sql = "SELECT COUNT(*) FROM bookings WHERE renter_id = ? AND property_id = ? "
				+ "AND booking_status IN ('PENDING', 'APPROVED')";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, renterId, propertyId);
		return count != null && count > 0;
	}

	public int updateStatus(int bookingId, String status) {
		String sql = "UPDATE bookings SET booking_status = ? WHERE booking_id = ?";
		return jdbcTemplate.update(sql, status, bookingId);
	}

	// renter can cancel only his own pending booking
	public int cancelByRenter(int bookingId, int renterId) {
		String sql = "UPDATE bookings SET booking_status = 'CANCELLED' "
				+ "WHERE booking_id = ? AND renter_id = ? AND booking_status = 'PENDING'";
		return jdbcTemplate.update(sql, bookingId, renterId);
	}

	// when owner approves one booking, other pending requests of same property are rejected
	public int rejectOtherPending(int propertyId, int approvedBookingId) {
		String sql = "UPDATE bookings SET booking_status = 'REJECTED' "
				+ "WHERE property_id = ? AND booking_id <> ? AND booking_status = 'PENDING'";
		return jdbcTemplate.update(sql, propertyId, approvedBookingId);
	}

	public int countByRenterAndStatus(int renterId, String status) {
		String sql = "SELECT COUNT(*) FROM bookings WHERE renter_id = ? AND booking_status = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, renterId, status);
		return count == null ? 0 : count;
	}

	public int countByOwnerAndStatus(int ownerId, String status) {
		String sql = "SELECT COUNT(*) FROM bookings WHERE owner_id = ? AND booking_status = ?";
		Integer count = jdbcTemplate.queryForObject(sql, Integer.class, ownerId, status);
		return count == null ? 0 : count;
	}

	public int countAll() {
		Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM bookings", Integer.class);
		return count == null ? 0 : count;
	}

}
