<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Booking Requests</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="bookings" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Booking Requests</h3>
		<p class="text-muted">Bookings made for your properties.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-success">${message}</div>
		</c:if>
		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<c:if test="${empty bookings}">
			<div class="alert alert-warning">No booking requests yet.</div>
		</c:if>

		<c:forEach var="b" items="${bookings}">
			<div class="record-card">
				<img src="${b.propertyImage}" alt="property" onerror="this.src='https://via.placeholder.com/150x110?text=No+Image'">
				<div class="info">
					<div class="d-flex justify-content-between">
						<h6>${b.propertyTitle}</h6>
						<span class="badge-status status-${fn:toLowerCase(b.bookingStatus)}">${b.bookingStatus}</span>
					</div>
					<p class="text-muted small mb-2">
						<i class="fa-solid fa-location-dot"></i> ${b.propertyLocation}
					</p>
					<div class="row small">
						<div class="col-3"><span class="label-small">Booking Date</span><br>${b.bookingDate}</div>
						<div class="col-3"><span class="label-small">Move-in</span><br>${b.moveInDate}</div>
						<div class="col-3"><span class="label-small">Move-out</span><br>${b.moveOutDate}</div>
						<div class="col-3"><span class="label-small">Total Amount</span><br>
							<b>$<fmt:formatNumber value="${b.totalAmount}" pattern="#,##0" /></b></div>
					</div>
					<hr class="my-2">
					<!-- ownerName and ownerPhone hold the renter details here -->
					<span class="small"><i class="fa-solid fa-user"></i> Renter: <b>${b.ownerName}</b>
						&nbsp; <i class="fa-solid fa-phone"></i> ${b.ownerPhone}</span>

					<!-- owner can approve or reject only pending bookings -->
					<c:if test="${b.bookingStatus == 'PENDING'}">
						<div class="float-end">
							<form action="/owner/booking-action" method="post" class="d-inline">
								<input type="hidden" name="bookingId" value="${b.bookingId}">
								<input type="hidden" name="action" value="approve">
								<button type="submit" class="btn btn-green btn-sm">Approve</button>
							</form>
							<form action="/owner/booking-action" method="post" class="d-inline"
								onsubmit="return confirm('Reject this booking request?');">
								<input type="hidden" name="bookingId" value="${b.bookingId}">
								<input type="hidden" name="action" value="reject">
								<button type="submit" class="btn btn-outline-danger btn-sm">Reject</button>
							</form>
						</div>
					</c:if>

					<!-- after approval owner creates the lease agreement -->
					<c:if test="${b.bookingStatus == 'APPROVED' && b.leaseCount == 0}">
						<a href="/owner/create-lease?bookingId=${b.bookingId}" class="btn btn-green btn-sm float-end">Create Lease Agreement</a>
					</c:if>
					<c:if test="${b.bookingStatus == 'APPROVED' && b.leaseCount > 0}">
						<a href="/owner/leases" class="btn btn-outline-success btn-sm float-end">View Lease</a>
					</c:if>
				</div>
			</div>
		</c:forEach>
	</div>

</body>
</html>
