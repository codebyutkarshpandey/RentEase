<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Renter Dashboard</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
<link rel="stylesheet" href="/css/renter.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="dashboard" />
	</jsp:include>

	<div class="main-content">
		<div class="d-flex justify-content-between align-items-center mb-4">
			<div>
				<h3 class="page-title mb-0">Welcome back, ${user.fullName}!</h3>
				<small class="text-muted">Here is a quick overview of your rental activity.</small>
			</div>
			<a href="/renter/properties" class="btn btn-green"><i class="fa-solid fa-magnifying-glass"></i> Find a Property</a>
		</div>

		<!-- statistic cards -->
		<div class="row g-3 mb-4">
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${savedCount}</h2>
					<span class="text-muted">Saved Properties</span>
				</div>
			</div>
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${activeBookings}</h2>
					<span class="text-muted">Approved Bookings</span>
				</div>
			</div>
			<div class="col-md-3">
				<div class="stat-card">
					<h2>${leaseCount}</h2>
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

		<h5 class="page-title">Quick Actions</h5>
		<div class="row g-3 mt-1">
			<div class="col-md-3">
				<div class="action-card">
					<h6>Browse Properties</h6>
					<p class="text-muted small">Explore available apartments, houses, villas and studios.</p>
					<a href="/renter/properties" class="btn btn-outline-success btn-sm">Browse Now</a>
				</div>
			</div>
			<div class="col-md-3">
				<div class="action-card">
					<h6>My Bookings</h6>
					<p class="text-muted small">See your booking records with dates, amount and status.</p>
					<a href="/renter/bookings" class="btn btn-outline-success btn-sm">View Bookings</a>
				</div>
			</div>
			<div class="col-md-3">
				<div class="action-card">
					<h6>Lease Agreements</h6>
					<p class="text-muted small">Open your lease agreements and their terms.</p>
					<a href="/renter/leases" class="btn btn-outline-success btn-sm">View Leases</a>
				</div>
			</div>
			<div class="col-md-3">
				<div class="action-card">
					<h6>My Profile</h6>
					<p class="text-muted small">Update your name and phone number.</p>
					<a href="/profile" class="btn btn-outline-success btn-sm">Edit Profile</a>
				</div>
			</div>
		</div>
	</div>

</body>
</html>
