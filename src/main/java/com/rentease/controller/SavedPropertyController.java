package com.rentease.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

import com.rentease.dao.SavedPropertyDAO;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

// these are the GET versions of save/remove, same work is done by RenterController with POST
@Controller
public class SavedPropertyController {

	@Autowired
	private SavedPropertyDAO savedPropertyDAO;

	@GetMapping("/renter/save-property/{propertyId}")
	public String saveProperty(@PathVariable int propertyId, HttpSession session) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}

		savedPropertyDAO.saveProperty(user.getUserId(), propertyId);
		return "redirect:/properties";
	}

	@GetMapping("/renter/remove-saved-property/{propertyId}")
	public String removeSavedProperty(@PathVariable int propertyId, HttpSession session) {
		User user = (User) session.getAttribute("loggedUser");
		if (user == null) {
			return "redirect:/login";
		}

		savedPropertyDAO.removeSavedProperty(user.getUserId(), propertyId);
		return "redirect:/renter/saved-properties";
	}

}
