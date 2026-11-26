package com.rentease.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.rentease.dao.BookingDAO;
import com.rentease.dao.LeaseAgreementDAO;
import com.rentease.dao.PropertyDAO;
import com.rentease.dao.UserDAO;
import com.rentease.model.Property;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class AdminController {

	@Autowired
	private UserDAO userDAO;

	@Autowired
	private PropertyDAO propertyDAO;

	@Autowired
	private BookingDAO bookingDAO;

	@Autowired
	private LeaseAgreementDAO leaseAgreementDAO;

	@GetMapping("/admin/dashboard")
	public String adminDashboard(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		model.addAttribute("user", user);
		model.addAttribute("ownerCount", userDAO.countByRole("OWNER"));
		model.addAttribute("renterCount", userDAO.countByRole("RENTER"));
		model.addAttribute("propertyCount", propertyDAO.countAll());
		model.addAttribute("bookingCount", bookingDAO.countAll());
		model.addAttribute("leaseCount", leaseAgreementDAO.countAll());
		return "admin/dashboard";
	}

	@GetMapping("/admin/users")
	public String manageUsers(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		model.addAttribute("users", userDAO.getAllUsers());
		return "admin/users";
	}

	@PostMapping("/admin/delete-user")
	public String deleteUser(@RequestParam int userId, HttpSession session, RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		try {
			int rows = userDAO.deleteUser(userId);
			if (rows > 0) {
				redirectAttributes.addFlashAttribute("message", "User deleted.");
			} else {
				redirectAttributes.addFlashAttribute("error", "Admin account cannot be deleted.");
			}
		} catch (Exception e) {
			// foreign key error, user has properties / bookings / messages
			e.printStackTrace();
			redirectAttributes.addFlashAttribute("error",
					"This user has properties, bookings or messages, so it cannot be deleted.");
		}
		return "redirect:/admin/users";
	}

	@GetMapping("/admin/properties")
	public String manageProperties(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		model.addAttribute("properties", propertyDAO.getAllProperties());
		return "admin/properties";
	}

	// hide (INACTIVE) or show (AVAILABLE) a listing
	@PostMapping("/admin/toggle-property")
	public String toggleProperty(@RequestParam int propertyId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		Property property = propertyDAO.getPropertyById(propertyId);
		if (property == null) {
			redirectAttributes.addFlashAttribute("error", "Property not found.");
		} else if (property.getStatus().equalsIgnoreCase("AVAILABLE")) {
			propertyDAO.updateStatus(propertyId, "INACTIVE");
			redirectAttributes.addFlashAttribute("message", "Property is hidden from renters now.");
		} else if (property.getStatus().equalsIgnoreCase("INACTIVE")) {
			propertyDAO.updateStatus(propertyId, "AVAILABLE");
			redirectAttributes.addFlashAttribute("message", "Property is visible to renters again.");
		} else {
			redirectAttributes.addFlashAttribute("error", "Booked property cannot be changed.");
		}
		return "redirect:/admin/properties";
	}

	@GetMapping("/admin/bookings")
	public String allBookings(HttpSession session, Model model) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}
		if (!user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/";
		}

		model.addAttribute("bookings", bookingDAO.getAllBookings());
		return "admin/bookings";
	}

}
