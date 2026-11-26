package com.rentease.controller;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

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
import com.rentease.dao.SavedPropertyDAO;
import com.rentease.model.Booking;
import com.rentease.model.Property;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class RenterController {

	@Autowired
	private PropertyDAO propertyDAO;

	@Autowired
	private SavedPropertyDAO savedPropertyDAO;

	@Autowired
	private BookingDAO bookingDAO;

	@Autowired
	private LeaseAgreementDAO leaseAgreementDAO;

	@Autowired
	private MessageDao messageDao;

	@GetMapping("/renter/dashboard")
	public String renterDashboard(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		int id = user.getUserId();
		model.addAttribute("savedCount", savedPropertyDAO.getSavedPropertyCount(id));
		model.addAttribute("activeBookings", bookingDAO.countByRenterAndStatus(id, "APPROVED"));
		model.addAttribute("leaseCount", leaseAgreementDAO.countByRenterAndStatus(id, "ACTIVE"));
		model.addAttribute("unreadCount", messageDao.countUnread(id));
		model.addAttribute("user", user);
		return "renter/dashboard";
	}

	@GetMapping("/renter/properties")
	public String exploreProperties(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		model.addAttribute("properties", propertyDAO.getAllAvailableProperties());
		model.addAttribute("selectedType", "All");
		return "renter/properties";
	}

	@PostMapping("/renter/save-property")
	public String saveProperty(@RequestParam int propertyId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		int result = savedPropertyDAO.saveProperty(user.getUserId(), propertyId);
		if (result == 0) {
			redirectAttributes.addFlashAttribute("message", "This property is already saved.");
		} else {
			redirectAttributes.addFlashAttribute("message", "Property saved successfully!");
		}
		return "redirect:/renter/properties";
	}

	@GetMapping("/renter/saved-properties")
	public String savedProperties(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		model.addAttribute("properties", savedPropertyDAO.getSavedProperties(user.getUserId()));
		return "renter/saved-properties";
	}

	@PostMapping("/renter/remove-saved-property")
	public String removeSavedProperty(@RequestParam int propertyId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		savedPropertyDAO.removeSavedProperty(user.getUserId(), propertyId);
		redirectAttributes.addFlashAttribute("message", "Property removed from saved list.");
		return "redirect:/renter/saved-properties";
	}

	@GetMapping("/renter/bookings")
	public String myBookings(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		model.addAttribute("bookings", bookingDAO.getBookingsByRenter(user.getUserId()));
		return "renter/my-bookings";
	}

	// renter sends booking request from the property details page
	@PostMapping("/renter/book")
	public String bookProperty(@RequestParam int propertyId, @RequestParam String moveInDate,
			@RequestParam String moveOutDate, HttpSession session, RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		String backUrl = "redirect:/property/" + propertyId;

		Property property = propertyDAO.getPropertyById(propertyId);
		if (property == null) {
			return "redirect:/properties";
		}
		if (!property.getStatus().equalsIgnoreCase("AVAILABLE")) {
			redirectAttributes.addFlashAttribute("error", "This property is not available for booking.");
			return backUrl;
		}

		LocalDate moveIn;
		LocalDate moveOut;
		try {
			moveIn = LocalDate.parse(moveInDate);
			moveOut = LocalDate.parse(moveOutDate);
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("error", "Please select valid dates.");
			return backUrl;
		}

		if (moveIn.isBefore(LocalDate.now())) {
			redirectAttributes.addFlashAttribute("error", "Move-in date cannot be in the past.");
			return backUrl;
		}
		if (!moveOut.isAfter(moveIn)) {
			redirectAttributes.addFlashAttribute("error", "Move-out date must be after move-in date.");
			return backUrl;
		}
		if (bookingDAO.hasOpenBooking(user.getUserId(), propertyId)) {
			redirectAttributes.addFlashAttribute("error",
					"You already have a pending or approved booking for this property.");
			return backUrl;
		}

		// total = rent for all months + security deposit (minimum 1 month)
		long months = ChronoUnit.MONTHS.between(moveIn, moveOut);
		if (months < 1) {
			months = 1;
		}
		double total = property.getMonthlyRent() * months + property.getSecurityDeposit();

		Booking booking = new Booking();
		booking.setPropertyId(propertyId);
		booking.setRenterId(user.getUserId());
		booking.setOwnerId(property.getOwnerId());
		booking.setMoveInDate(moveIn);
		booking.setMoveOutDate(moveOut);
		booking.setTotalAmount(total);
		bookingDAO.createBooking(booking);

		redirectAttributes.addFlashAttribute("message", "Booking request sent to the owner.");
		return "redirect:/renter/bookings";
	}

	@PostMapping("/renter/cancel-booking")
	public String cancelBooking(@RequestParam int bookingId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		int rows = bookingDAO.cancelByRenter(bookingId, user.getUserId());
		if (rows > 0) {
			redirectAttributes.addFlashAttribute("message", "Booking cancelled.");
		} else {
			redirectAttributes.addFlashAttribute("error", "Only pending bookings can be cancelled.");
		}
		return "redirect:/renter/bookings";
	}

	@GetMapping("/renter/leases")
	public String leaseAgreements(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		model.addAttribute("leases", leaseAgreementDAO.getLeasesByRenter(user.getUserId()));
		return "renter/lease-agreements";
	}

	// renter accepts or declines the lease made by owner
	@PostMapping("/renter/lease-action")
	public String leaseAction(@RequestParam int leaseId, @RequestParam String action, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/";
		}

		String newStatus;
		if (action.equals("accept")) {
			newStatus = "ACTIVE";
		} else if (action.equals("decline")) {
			newStatus = "REJECTED";
		} else {
			return "redirect:/renter/leases";
		}

		int rows = leaseAgreementDAO.updateStatusByRenter(leaseId, user.getUserId(), newStatus);
		if (rows > 0 && newStatus.equals("ACTIVE")) {
			redirectAttributes.addFlashAttribute("message", "Lease agreement accepted. It is now active.");
		} else if (rows > 0) {
			redirectAttributes.addFlashAttribute("message", "Lease agreement declined.");
		} else {
			redirectAttributes.addFlashAttribute("error", "This lease agreement cannot be changed now.");
		}
		return "redirect:/renter/leases";
	}

}
