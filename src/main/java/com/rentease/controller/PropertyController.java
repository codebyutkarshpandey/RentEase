package com.rentease.controller;

import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;

import com.rentease.dao.PropertyDAO;
import com.rentease.dao.SavedPropertyDAO;
import com.rentease.dao.UserDAO;
import com.rentease.model.Property;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class PropertyController {

	@Autowired
	private PropertyDAO propertyDAO;

	@Autowired
	private SavedPropertyDAO savedPropertyDAO;

	@Autowired
	private UserDAO userDAO;

	// this page can be opened without login
	@GetMapping("/properties")
	public String viewProperties(@RequestParam(required = false) String type, Model model) {

		List<Property> properties;

		if (type == null || type.isEmpty() || type.equalsIgnoreCase("All")) {
			properties = propertyDAO.getAllAvailableProperties();
			type = "All";
		} else {
			properties = propertyDAO.getPropertiesByType(type);
		}

		model.addAttribute("properties", properties);
		model.addAttribute("selectedType", type);
		return "renter/properties";
	}

	// View Details page, also open for visitors
	@GetMapping("/property/{id}")
	public String propertyDetails(@PathVariable int id, HttpSession session, Model model) {

		Property property = propertyDAO.getPropertyById(id);
		if (property == null) {
			return "redirect:/properties";
		}

		User user = (User) session.getAttribute("loggedUser");

		// inactive property (hidden by admin) can be seen only by admin or its owner
		if (property.getStatus().equalsIgnoreCase("INACTIVE")) {
			boolean allowed = user != null
					&& (user.getRole().equalsIgnoreCase("ADMIN") || user.getUserId() == property.getOwnerId());
			if (!allowed) {
				return "redirect:/properties";
			}
		}

		boolean saved = false;
		if (user != null && user.getRole().equalsIgnoreCase("RENTER")) {
			saved = savedPropertyDAO.isPropertySaved(user.getUserId(), id);
		}

		model.addAttribute("property", property);
		model.addAttribute("owner", userDAO.getUserById(property.getOwnerId()));
		model.addAttribute("saved", saved);
		model.addAttribute("today", LocalDate.now().toString());
		return "property-details";
	}

}
