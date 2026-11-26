<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - My Bookings</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
<link rel="stylesheet" href="/css/renter.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="bookings" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">My Bookings</h3>
		<p class="text-muted">All your booking records in one place.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-success">${message}</div>
		</c:if>
		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<c:if test="${empty bookings}">
			<div class="alert alert-warning">You do not have any bookings yet.</div>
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
							<b>&#8377;<fmt:formatNumber value="${b.totalAmount}" pattern="#,##0" /></b></div>
					</div>
					<hr class="my-2">
					<span class="small"><i class="fa-solid fa-user"></i> Owner: <b>${b.ownerName}</b>
						&nbsp; <i class="fa-solid fa-phone"></i> ${b.ownerPhone}</span>

					<c:if test="${b.bookingStatus == 'PENDING'}">
						<form action="/renter/cancel-booking" method="post" class="d-inline float-end"
							onsubmit="return confirm('Cancel this booking request?');">
							<input type="hidden" name="bookingId" value="${b.bookingId}">
							<button type="submit" class="btn btn-outline-danger btn-sm">Cancel Booking</button>
						</form>
					</c:if>
					<c:if test="${b.bookingStatus == 'APPROVED' && b.leaseCount > 0}">
						<a href="/renter/leases" class="btn btn-outline-success btn-sm float-end">View Lease</a>
					</c:if>
					<c:if test="${b.bookingStatus == 'APPROVED' && b.leaseCount == 0}">
						<span class="small text-muted float-end">Waiting for owner to create the lease</span>
					</c:if>
				</div>
			</div>
		</c:forEach>
	</div>

</body>
</html>
