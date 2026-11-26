package com.rentease.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.rentease.dao.UserDAO;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class AuthController {

	@Autowired
	private UserDAO userDAO;

	@GetMapping("/register")
	public String registerPage() {
		return "register";
	}

	@PostMapping("/register")
	public String registerUser(@RequestParam String fullName, @RequestParam String email,
			@RequestParam String phone, @RequestParam String password, @RequestParam String role,
			Model model, RedirectAttributes redirectAttributes) {

		email = email.trim().toLowerCase();

		// only these two roles can register, admin is created in database
		if (!role.equalsIgnoreCase("RENTER") && !role.equalsIgnoreCase("OWNER")) {
			model.addAttribute("error", "Please select a valid role.");
			return "register";
		}

		try {
			if (userDAO.emailExists(email)) {
				model.addAttribute("error", "This email is already registered.");
				return "register";
			}

			User user = new User(fullName.trim(), email, password, phone.trim(), role.toUpperCase());
			userDAO.registerUser(user);

			redirectAttributes.addFlashAttribute("success", "Registration successful! Please login with your credentials.");
			return "redirect:/login";
		} catch (Exception e) {
			e.printStackTrace();
			model.addAttribute("error", "Something went wrong, please try again.");
			return "register";
		}
	}

	@GetMapping("/login")
	public String loginPage() {
		return "login";
	}

	@PostMapping("/login")
	public String loginUser(@RequestParam String email, @RequestParam String password, HttpSession session,
			Model model) {

		User user = userDAO.loginUser(email.trim(), password);

		if (user == null) {
			model.addAttribute("error", "Invalid email or password.");
			return "login";
		}

		session.setAttribute("loggedUser", user);

		if (user.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/admin/dashboard";
		} else if (user.getRole().equalsIgnoreCase("OWNER")) {
			return "redirect:/owner/dashboard";
		} else {
			return "redirect:/renter/dashboard";
		}
	}

	@GetMapping("/logout")
	public String logout(HttpSession session) {
		session.invalidate();
		return "redirect:/";
	}

}
