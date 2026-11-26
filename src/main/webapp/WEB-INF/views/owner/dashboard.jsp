<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Owner Dashboard</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="dashboard" />
	</jsp:include>

	<div class="main-content">
		<div class="d-flex justify-content-between align-items-center mb-4">
			<div>
				<h3 class="page-title mb-0">Welcome, ${user.fullName}!</h3>
				<small class="text-muted">Manage your listings, bookings and lease agreements.</small>
			</div>
			<a href="/owner/add-property" class="btn btn-green"><i class="fa-solid fa-plus"></i> Add New Property</a>
		</div>

		<div class="row g-3 mb-4">
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${totalProperties}</h2>
					<span class="text-muted">Total Properties</span>
				</div>
			</div>
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${pendingBookings}</h2>
					<a href="/owner/bookings" class="text-muted text-decoration-none">Pending Booking Requests</a>
				</div>
			</div>
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${activeLeases}</h2>
					<span class="text-muted">Active Leases</span>
				</div>
			</div>
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${unreadCount}</h2>
					<a href="/messages" class="text-muted text-decoration-none">Unread Messages</a>
				</div>
			</div>
		</div>

		<div class="d-flex justify-content-between">
			<h5 class="page-title">My Properties</h5>
			<a href="/owner/properties">View all</a>
		</div>

		<c:if test="${empty properties}">
			<div class="alert alert-warning mt-2">You have not added any property yet.</div>
		</c:if>

		<div class="row g-4 mt-1">
			<c:forEach var="p" items="${properties}">
				<div class="col-md-6 col-xl-3">
					<div class="property-card">
						<img src="${p.imageUrl}" alt="property image" onerror="this.src='https://via.placeholder.com/400x250?text=No+Image'">
						<div class="card-body">
							<span class="badge-status status-${fn:toLowerCase(p.status)}">${p.status}</span>
							<h6 class="mt-2">${p.title}</h6>
							<p class="text-muted small mb-1">
								<i class="fa-solid fa-location-dot"></i> ${p.location}, ${p.city}
							</p>
							<div class="rent-text">
								$<fmt:formatNumber value="${p.monthlyRent}" pattern="#,##0" />
								<small class="text-muted fs-6">/ month</small>
							</div>
							<span class="tag">${p.propertyType}</span>
							<span class="tag">${p.furnishedStatus}</span>
						</div>
					</div>
				</div>
			</c:forEach>
		</div>
	</div>

</body>
</html>
