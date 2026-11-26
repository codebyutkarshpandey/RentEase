package com.rentease.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.rentease.dao.ConversationDao;
import com.rentease.dao.MessageDao;
import com.rentease.dao.PropertyDAO;
import com.rentease.dao.UserDAO;
import com.rentease.model.Conversation;
import com.rentease.model.Message;
import com.rentease.model.Property;
import com.rentease.model.User;

import jakarta.servlet.http.HttpSession;

@Controller
public class ChatController {

	@Autowired
	private ConversationDao conversationDao;

	@Autowired
	private MessageDao messageDao;

	@Autowired
	private PropertyDAO propertyDAO;

	@Autowired
	private UserDAO userDAO;

	// list of all conversations of the logged in renter / owner
	@GetMapping("/messages")
	public String messagesPage(HttpSession session, Model model) {
		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}
		if (loggedUser.getRole().equalsIgnoreCase("ADMIN")) {
			return "redirect:/admin/dashboard";
		}

		boolean isOwner = loggedUser.getRole().equalsIgnoreCase("OWNER");
		List<Conversation> conversations = conversationDao.getConversationsForUser(loggedUser.getUserId(), isOwner);

		model.addAttribute("conversations", conversations);
		return "messages";
	}

	// renter clicks the chat icon of a property
	@GetMapping("/chat")
	public String openChat(@RequestParam int propertyId, HttpSession session) {

		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}

		// owner and admin use the messages page, they reply to renters from there
		if (!loggedUser.getRole().equalsIgnoreCase("RENTER")) {
			return "redirect:/messages";
		}

		Property property = propertyDAO.getPropertyById(propertyId);
		if (property == null) {
			return "redirect:/properties";
		}

		int renterId = loggedUser.getUserId();
		int ownerId = property.getOwnerId();

		Conversation conversation = conversationDao.findConversation(renterId, ownerId, propertyId);
		if (conversation == null) {
			conversationDao.createConversation(renterId, ownerId, propertyId);
			conversation = conversationDao.findConversation(renterId, ownerId, propertyId);
		}

		return "redirect:/chat/conversation?conversationId=" + conversation.getConversationId();
	}

	// chat screen, used by both renter and owner
	@GetMapping("/chat/conversation")
	public String openConversation(@RequestParam int conversationId, HttpSession session, Model model) {

		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}

		Conversation conversation = conversationDao.findById(conversationId);
		if (conversation == null) {
			return "redirect:/messages";
		}

		// only the renter or the owner of this conversation can open it
		int myId = loggedUser.getUserId();
		if (conversation.getRenterId() != myId && conversation.getOwnerId() != myId) {
			return "redirect:/messages";
		}

		int otherId = conversation.getRenterId();
		if (myId == conversation.getRenterId()) {
			otherId = conversation.getOwnerId();
		}

		List<Message> messages = messageDao.getMessages(conversationId);
		messageDao.markMessagesAsRead(conversationId, myId);

		model.addAttribute("property", propertyDAO.getPropertyById(conversation.getPropertyId()));
		model.addAttribute("otherUser", userDAO.getUserById(otherId));
		model.addAttribute("conversation", conversation);
		model.addAttribute("messages", messages);
		return "chat";
	}

	@PostMapping("/chat/send")
	public String sendMessage(@RequestParam int conversationId, @RequestParam String message,
			HttpSession session) {

		User loggedUser = (User) session.getAttribute("loggedUser");
		if (loggedUser == null) {
			return "redirect:/login";
		}

		Conversation conversation = conversationDao.findById(conversationId);
		if (conversation == null) {
			return "redirect:/messages";
		}

		int myId = loggedUser.getUserId();
		if (conversation.getRenterId() != myId && conversation.getOwnerId() != myId) {
			return "redirect:/messages";
		}

		// ignore empty messages
		if (message == null || message.trim().isEmpty()) {
			return "redirect:/chat/conversation?conversationId=" + conversationId;
		}

		// receiver is the other person of the conversation
		int receiverId = conversation.getRenterId();
		if (myId == conversation.getRenterId()) {
			receiverId = conversation.getOwnerId();
		}

		Message m = new Message();
		m.setConversationId(conversationId);
		m.setSenderId(myId);
		m.setReceiverId(receiverId);
		m.setPropertyId(conversation.getPropertyId());
		m.setMessage(message.trim());
		messageDao.sendMessage(m);
		conversationDao.updateLastMessage(conversationId);

		return "redirect:/chat/conversation?conversationId=" + conversationId;
	}

}
