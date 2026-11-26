<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Property Rental Marketplace</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<!-- navbar -->
	<nav class="top-nav d-flex justify-content-between align-items-center">
		<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
		<div>
			<a href="/properties" class="me-3 text-decoration-none text-dark">Properties</a>
			<a href="#how" class="me-3 text-decoration-none text-dark">How It Works</a>

			<c:choose>
				<c:when test="${not empty sessionScope.loggedUser}">
					<c:if test="${sessionScope.loggedUser.role == 'OWNER'}">
						<a href="/owner/dashboard" class="btn btn-green btn-sm">Dashboard</a>
					</c:if>
					<c:if test="${sessionScope.loggedUser.role == 'ADMIN'}">
						<a href="/admin/dashboard" class="btn btn-green btn-sm">Dashboard</a>
					</c:if>
					<c:if test="${sessionScope.loggedUser.role == 'RENTER'}">
						<a href="/renter/dashboard" class="btn btn-green btn-sm">Dashboard</a>
					</c:if>
					<a href="/logout" class="btn btn-outline-secondary btn-sm">Logout</a>
				</c:when>
				<c:otherwise>
					<a href="/login" class="btn btn-outline-secondary btn-sm">Login</a>
					<a href="/register" class="btn btn-green btn-sm">Register</a>
				</c:otherwise>
			</c:choose>
		</div>
	</nav>

	<!-- hero section -->
	<div class="hero">
		<h1>Find Your Perfect Rental Home Today</h1>
		<p class="lead">Browse apartments, houses, villas and studios. Save your favourites and chat directly with owners.</p>

		<form action="/properties" method="get" class="search-box">
			<div class="row g-2">
				<div class="col-md-5">
					<input type="text" name="location" id="location" class="form-control" placeholder="City or locality">
				</div>
				<div class="col-md-3">
					<button type="button" class="btn btn-outline-secondary w-100" onclick="getLocation()">
						<i class="fa-solid fa-location-crosshairs"></i> My location
					</button>
				</div>
				<div class="col-md-2">
					<select name="type" class="form-select">
						<option value="">All Types</option>
						<option value="Apartment">Apartment</option>
						<option value="House">House</option>
						<option value="Villa">Villa</option>
						<option value="Studio">Studio</option>
					</select>
				</div>
				<div class="col-md-2">
					<button type="submit" class="btn btn-green w-100">Search</button>
				</div>
			</div>
		</form>
	</div>

	<!-- how it works -->
	<div class="container mt-5" id="how">
		<h3 class="text-center page-title mb-4">How It Works</h3>
		<div class="row g-4">
			<div class="col-md-4">
				<div class="step-box">
					<i class="fa-solid fa-magnifying-glass"></i>
					<h5>1. Browse</h5>
					<p>See all available properties on one page and filter them by type.</p>
				</div>
			</div>
			<div class="col-md-4">
				<div class="step-box">
					<i class="fa-solid fa-comments"></i>
					<h5>2. Chat with owner</h5>
					<p>Ask your questions about a property directly to its owner.</p>
				</div>
			</div>
			<div class="col-md-4">
				<div class="step-box">
					<i class="fa-solid fa-file-contract"></i>
					<h5>3. Bookings and leases</h5>
					<p>Keep your booking and lease agreement records at one place.</p>
				</div>
			</div>
		</div>
	</div>

	<div class="footer">
		<p class="mb-0">&copy; 2026 RentEase - Property Rental Marketplace</p>
	</div>

	<script>
		// fills the location box using browser geolocation
		function getLocation() {
			if (navigator.geolocation) {
				navigator.geolocation.getCurrentPosition(function(pos) {
					document.getElementById("location").value = pos.coords.latitude.toFixed(3) + ", "
							+ pos.coords.longitude.toFixed(3);
				});
			} else {
				alert("Geolocation is not supported by your browser");
			}
		}
	</script>
</body>
</html>
