<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Admin Dashboard</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="dashboard" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title mb-0">Admin Dashboard</h3>
		<p class="text-muted">Welcome ${user.fullName}, here is the overview of the whole platform.</p>

		<div class="row g-3 mb-4">
			<div class="col-md-4">
				<div class="stat-card">
					<h2>${ownerCount}</h2>
					<span class="text-muted">Property Owners</span>
				</div>
			</div>
			<div class="col-md-4">
				<div class="stat-card">
					<h2>${renterCount}</h2>
					<span class="text-muted">Renters</span>
				</div>
			</div>
			<div class="col-md-4">
				<div class="stat-card">
					<h2>${propertyCount}</h2>
					<span class="text-muted">Total Properties</span>
				</div>
			</div>
			<div class="col-md-4">
				<div class="stat-card">
					<h2>${bookingCount}</h2>
					<span class="text-muted">Total Bookings</span>
				</div>
			</div>
			<div class="col-md-4">
				<div class="stat-card">
					<h2>${leaseCount}</h2>
					<span class="text-muted">Lease Agreements</span>
				</div>
			</div>
		</div>

		<h5 class="page-title">Quick Actions</h5>
		<div class="row g-3 mt-1">
			<div class="col-md-4">
				<div class="action-card">
					<h6>Manage Users</h6>
					<p class="text-muted small">See all registered users and remove accounts.</p>
					<a href="/admin/users" class="btn btn-outline-success btn-sm">Open</a>
				</div>
			</div>
			<div class="col-md-4">
				<div class="action-card">
					<h6>Manage Properties</h6>
					<p class="text-muted small">Hide or show the property listings.</p>
					<a href="/admin/properties" class="btn btn-outline-success btn-sm">Open</a>
				</div>
			</div>
			<div class="col-md-4">
				<div class="action-card">
					<h6>All Bookings</h6>
					<p class="text-muted small">View the bookings of all renters and owners.</p>
					<a href="/admin/bookings" class="btn btn-outline-success btn-sm">Open</a>
				</div>
			</div>
		</div>
	</div>

</body>
</html>
