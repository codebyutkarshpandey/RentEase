<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Chat</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<nav class="top-nav d-flex justify-content-between align-items-center">
		<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
		<div>
			<c:if test="${sessionScope.loggedUser.role == 'OWNER'}">
				<a href="/owner/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
			</c:if>
			<c:if test="${sessionScope.loggedUser.role == 'RENTER'}">
				<a href="/renter/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
				<a href="/properties" class="me-3 text-decoration-none text-dark">Properties</a>
			</c:if>
			<a href="/messages" class="me-3 text-decoration-none text-dark">Messages</a>
			<a href="/profile" class="me-3 text-decoration-none text-dark">My Profile</a>
			<a href="/logout" class="btn btn-outline-secondary btn-sm">Logout</a>
		</div>
	</nav>

	<div class="chat-box">

		<!-- property details on top -->
		<div class="chat-header d-flex justify-content-between align-items-center">
			<div>
				<h5 class="mb-0">${property.title}</h5>
				<small class="text-muted"><i class="fa-solid fa-location-dot"></i> ${property.location}, ${property.city}
					- &#8377;<fmt:formatNumber value="${property.monthlyRent}" pattern="#,##0" /> / month</small>
				<a href="/property/${property.propertyId}" class="small ms-1">View details</a>
			</div>
			<div class="text-end">
				<b>${otherUser.fullName}</b><br>
				<small class="text-muted">
					<c:if test="${otherUser.role == 'OWNER'}">Property Owner</c:if>
					<c:if test="${otherUser.role != 'OWNER'}">Renter</c:if>
				</small>
			</div>
		</div>

		<div class="chat-messages" id="chatMessages">
			<c:if test="${empty messages}">
				<p class="text-muted text-center mt-5">No messages yet. Say hello!</p>
			</c:if>

			<c:forEach var="msg" items="${messages}">
				<c:choose>
					<c:when test="${msg.senderId == sessionScope.loggedUser.userId}">
						<div class="bubble sent">
							<c:out value="${msg.message}" />
							<small>${fn:replace(fn:substring(msg.sentAt, 0, 16), 'T', ' ')}</small>
						</div>
					</c:when>
					<c:otherwise>
						<div class="bubble received">
							<c:out value="${msg.message}" />
							<small>${fn:replace(fn:substring(msg.sentAt, 0, 16), 'T', ' ')}</small>
						</div>
					</c:otherwise>
				</c:choose>
			</c:forEach>
		</div>

		<!-- message form -->
		<div class="chat-footer">
			<form action="/chat/send" method="post" class="d-flex gap-2">
				<input type="hidden" name="conversationId" value="${conversation.conversationId}">
				<input type="text" name="message" class="form-control" placeholder="Type your message..." autocomplete="off">
				<button type="submit" class="btn btn-green"><i class="fa-solid fa-paper-plane"></i> Send</button>
			</form>
		</div>
	</div>

	<script>
		// scroll to the latest message
		var box = document.getElementById("chatMessages");
		box.scrollTop = box.scrollHeight;
	</script>
</body>
</html>
