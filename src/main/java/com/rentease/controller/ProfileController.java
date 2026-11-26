package com.rentease.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.rentease.dao.UserDAO;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class ProfileController {

	@Autowired
	private UserDAO userDAO;

	@GetMapping("/profile")
	public String showProfile(HttpSession session, Model model) {
		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}

		model.addAttribute("user", loggedUser);
		return "profile";
	}

	@PostMapping("/profile/update")
	public String updateProfile(@RequestParam String fullName, @RequestParam String phone, HttpSession session,
			Model model) {

		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}

		loggedUser.setFullName(fullName.trim());
		loggedUser.setPhone(phone.trim());

		int rows = userDAO.updateUser(loggedUser);
		if (rows > 0) {
			session.setAttribute("loggedUser", loggedUser);
			model.addAttribute("success", "Profile updated successfully!");
		} else {
			model.addAttribute("error", "Could not update profile.");
		}

		model.addAttribute("user", loggedUser);
		return "profile";
	}

}
