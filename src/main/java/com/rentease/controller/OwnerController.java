package com.rentease.controller;

import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.rentease.dao.BookingDAO;
import com.rentease.dao.LeaseAgreementDAO;
import com.rentease.dao.MessageDao;
import com.rentease.dao.PropertyDAO;
import com.rentease.model.Booking;
import com.rentease.model.LeaseAgreement;
import com.rentease.model.Property;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class OwnerController {

	@Autowired
	private PropertyDAO propertyDAO;

	@Autowired
	private BookingDAO bookingDAO;

	@Autowired
	private LeaseAgreementDAO leaseAgreementDAO;

	@Autowired
	private MessageDao messageDao;

	@GetMapping("/owner/dashboard")
	public String ownerDashboard(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		int id = user.getUserId();
		List<Property> properties = propertyDAO.getPropertiesByOwner(id);
		model.addAttribute("user", user);
		model.addAttribute("properties", properties);
		model.addAttribute("totalProperties", properties.size());
		model.addAttribute("pendingBookings", bookingDAO.countByOwnerAndStatus(id, "PENDING"));
		model.addAttribute("activeLeases", leaseAgreementDAO.countByOwnerAndStatus(id, "ACTIVE"));
		model.addAttribute("unreadCount", messageDao.countUnread(id));
		return "owner/dashboard";
	}

	@GetMapping("/owner/properties")
	public String myProperties(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		model.addAttribute("properties", propertyDAO.getPropertiesByOwner(user.getUserId()));
		return "owner/properties";
	}

	@GetMapping("/owner/add-property")
	public String showAddPropertyPage(HttpSession session) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		return "owner/add-property";
	}

	@PostMapping("/owner/add-property")
	public String addProperty(@RequestParam String title, @RequestParam String description,
			@RequestParam String propertyType, @RequestParam String location, @RequestParam String city,
			@RequestParam String state, @RequestParam double monthlyRent, @RequestParam double securityDeposit,
			@RequestParam String rentalType, @RequestParam int bedrooms, @RequestParam int bathrooms,
			@RequestParam int area, @RequestParam String furnishedStatus, @RequestParam String availableFrom,
			@RequestParam String imageUrl, HttpSession session) {

		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		Property p = new Property();
		p.setOwnerId(user.getUserId());
		p.setTitle(title);
		p.setDescription(description);
		p.setPropertyType(propertyType);
		p.setLocation(location);
		p.setCity(city);
		p.setState(state);
		p.setMonthlyRent(monthlyRent);
		p.setSecurityDeposit(securityDeposit);
		p.setRentalType(rentalType);
		p.setBedrooms(bedrooms);
		p.setBathrooms(bathrooms);
		p.setArea(area);
		p.setFurnishedStatus(furnishedStatus);
		p.setAvailableFrom(LocalDate.parse(availableFrom));
		p.setImageUrl(imageUrl);
		p.setStatus("AVAILABLE");

		propertyDAO.addProperty(p);

		return "redirect:/owner/dashboard";
	}

	@GetMapping("/owner/leases")
	public String ownerLeases(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		model.addAttribute("leases", leaseAgreementDAO.getLeasesByOwner(user.getUserId()));
		return "owner/lease-agreements";
	}

	@GetMapping("/owner/bookings")
	public String ownerBookings(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		model.addAttribute("bookings", bookingDAO.getBookingsByOwner(user.getUserId()));
		return "owner/bookings";
	}

	// approve or reject a booking request
	@PostMapping("/owner/booking-action")
	public String bookingAction(@RequestParam int bookingId, @RequestParam String action, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		Booking booking = bookingDAO.getBookingById(bookingId);

		// booking must belong to this owner and must be pending
		if (booking == null || booking.getOwnerId() != user.getUserId()
				|| !booking.getBookingStatus().equalsIgnoreCase("PENDING")) {
			redirectAttributes.addFlashAttribute("error", "This booking cannot be changed.");
			return "redirect:/owner/bookings";
		}

		if (action.equals("approve")) {
			Property property = propertyDAO.getPropertyById(booking.getPropertyId());
			if (property == null || !property.getStatus().equalsIgnoreCase("AVAILABLE")) {
				redirectAttributes.addFlashAttribute("error", "Property is not available, so booking cannot be approved.");
				return "redirect:/owner/bookings";
			}

			bookingDAO.updateStatus(bookingId, "APPROVED");
			propertyDAO.updateStatus(booking.getPropertyId(), "BOOKED");
			bookingDAO.rejectOtherPending(booking.getPropertyId(), bookingId);
			redirectAttributes.addFlashAttribute("message",
					"Booking approved. You can now create the lease agreement.");
		} else if (action.equals("reject")) {
			bookingDAO.updateStatus(bookingId, "REJECTED");
			redirectAttributes.addFlashAttribute("message", "Booking rejected.");
		}

		return "redirect:/owner/bookings";
	}

	// form for creating lease of an approved booking
	@GetMapping("/owner/create-lease")
	public String showCreateLease(@RequestParam int bookingId, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		Booking booking = bookingDAO.getBookingById(bookingId);
		if (booking == null || booking.getOwnerId() != user.getUserId()
				|| !booking.getBookingStatus().equalsIgnoreCase("APPROVED") || booking.getLeaseCount() > 0) {
			redirectAttributes.addFlashAttribute("error", "Lease agreement cannot be created for this booking.");
			return "redirect:/owner/bookings";
		}

		model.addAttribute("booking", booking);
		model.addAttribute("property", propertyDAO.getPropertyById(booking.getPropertyId()));
		return "owner/create-lease";
	}

	@PostMapping("/owner/create-lease")
	public String createLease(@RequestParam int bookingId, @RequestParam String leaseStartDate,
			@RequestParam String leaseEndDate, @RequestParam double monthlyRent,
			@RequestParam double securityDeposit, @RequestParam String terms, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		Booking booking = bookingDAO.getBookingById(bookingId);
		if (booking == null || booking.getOwnerId() != user.getUserId()
				|| !booking.getBookingStatus().equalsIgnoreCase("APPROVED") || booking.getLeaseCount() > 0) {
			redirectAttributes.addFlashAttribute("error", "Lease agreement cannot be created for this booking.");
			return "redirect:/owner/bookings";
		}

		LocalDate start;
		LocalDate end;
		try {
			start = LocalDate.parse(leaseStartDate);
			end = LocalDate.parse(leaseEndDate);
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("error", "Please enter valid lease dates.");
			return "redirect:/owner/create-lease?bookingId=" + bookingId;
		}
		if (!end.isAfter(start)) {
			redirectAttributes.addFlashAttribute("error", "Lease end date must be after start date.");
			return "redirect:/owner/create-lease?bookingId=" + bookingId;
		}

		LeaseAgreement lease = new LeaseAgreement();
		lease.setBookingId(bookingId);
		lease.setPropertyId(booking.getPropertyId());
		lease.setRenterId(booking.getRenterId());
		lease.setOwnerId(user.getUserId());
		// example: RE-2026-0007
		lease.setAgreementNumber("RE-" + LocalDate.now().getYear() + "-" + String.format("%04d", bookingId));
		lease.setLeaseStartDate(start);
		lease.setLeaseEndDate(end);
		lease.setMonthlyRent(monthlyRent);
		lease.setSecurityDeposit(securityDeposit);
		lease.setTerms(terms);
		leaseAgreementDAO.createLease(lease);

		redirectAttributes.addFlashAttribute("message", "Lease agreement created. Waiting for the renter to accept.");
		return "redirect:/owner/leases";
	}

	// owner ends an active lease, property becomes available again
	@PostMapping("/owner/terminate-lease")
	public String terminateLease(@RequestParam int leaseId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/";
		}

		LeaseAgreement lease = leaseAgreementDAO.findLeaseById(leaseId);
		if (lease == null || lease.getOwnerId() != user.getUserId()
				|| !lease.getAgreementStatus().equalsIgnoreCase("ACTIVE")) {
			redirectAttributes.addFlashAttribute("error", "Only your active leases can be terminated.");
			return "redirect:/owner/leases";
		}

		leaseAgreementDAO.updateStatus(leaseId, "TERMINATED");
		bookingDAO.updateStatus(lease.getBookingId(), "COMPLETED");
		propertyDAO.updateStatus(lease.getPropertyId(), "AVAILABLE");

		redirectAttributes.addFlashAttribute("message", "Lease terminated. Property is available again.");
		return "redirect:/owner/leases";
	}

}
