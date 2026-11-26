<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Messages</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<!-- same page is used by owner and renter, only sidebar is different -->
	<c:choose>
		<c:when test="${sessionScope.loggedUser.role == 'OWNER'}">
			<jsp:include page="owner/sidebar.jsp">
				<jsp:param name="active" value="messages" />
			</jsp:include>
		</c:when>
		<c:otherwise>
			<jsp:include page="renter/sidebar.jsp">
				<jsp:param name="active" value="messages" />
			</jsp:include>
		</c:otherwise>
	</c:choose>

	<div class="main-content">
		<h3 class="page-title">Messages</h3>
		<p class="text-muted">Your conversations about properties.</p>

		<c:if test="${empty conversations}">
			<div class="alert alert-warning">
				You have no messages yet.
				<c:if test="${sessionScope.loggedUser.role == 'RENTER'}">
					Open a property and click the chat icon to message the owner.
				</c:if>
			</div>
		</c:if>

		<c:forEach var="conv" items="${conversations}">
			<a href="/chat/conversation?conversationId=${conv.conversationId}" class="text-decoration-none text-dark">
				<div class="record-card">
					<div class="info">
						<div class="d-flex justify-content-between">
							<h6 class="mb-1"><i class="fa-solid fa-user"></i> ${conv.otherName}</h6>
							<c:if test="${conv.unreadCount > 0}">
								<span class="badge bg-danger">${conv.unreadCount} new</span>
							</c:if>
						</div>
						<span class="label-small">Property: ${conv.propertyTitle}</span>
						<p class="mb-0 small text-muted">
							<c:out value="${fn:length(conv.lastMessageText) > 80 ? fn:substring(conv.lastMessageText, 0, 80) : conv.lastMessageText}" />
						</p>
					</div>
				</div>
			</a>
		</c:forEach>
	</div>

</body>
</html>
