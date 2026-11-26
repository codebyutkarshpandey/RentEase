<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - All Bookings</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="bookings" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">All Bookings</h3>
		<p class="text-muted">Bookings of all renters and owners.</p>

		<c:if test="${empty bookings}">
			<div class="alert alert-warning">No bookings yet.</div>
		</c:if>

		<c:if test="${not empty bookings}">
			<table class="table table-striped bg-white align-middle">
				<thead>
					<tr>
						<th>ID</th>
						<th>Property</th>
						<th>Renter</th>
						<th>Owner</th>
						<th>Move-in</th>
						<th>Move-out</th>
						<th>Amount</th>
						<th>Status</th>
					</tr>
				</thead>
				<tbody>
					<c:forEach var="b" items="${bookings}">
						<tr>
							<td>${b.bookingId}</td>
							<td><c:out value="${b.propertyTitle}" /></td>
							<td>${b.renterName}</td>
							<td>${b.ownerName}</td>
							<td>${b.moveInDate}</td>
							<td>${b.moveOutDate}</td>
							<td>&#8377;<fmt:formatNumber value="${b.totalAmount}" pattern="#,##0" /></td>
							<td><span class="badge-status status-${fn:toLowerCase(b.bookingStatus)}">${b.bookingStatus}</span></td>
						</tr>
					</c:forEach>
				</tbody>
			</table>
		</c:if>
	</div>

</body>
</html>
