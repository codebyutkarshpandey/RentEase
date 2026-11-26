<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - ${property.title}</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<nav class="top-nav d-flex justify-content-between align-items-center">
		<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
		<div>
			<a href="/properties" class="me-3 text-decoration-none text-dark">Properties</a>
			<c:choose>
				<c:when test="${empty sessionScope.loggedUser}">
					<a href="/login" class="btn btn-outline-secondary btn-sm">Login</a>
					<a href="/register" class="btn btn-green btn-sm">Register</a>
				</c:when>
				<c:otherwise>
					<c:if test="${sessionScope.loggedUser.role == 'ADMIN'}">
						<a href="/admin/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
					</c:if>
					<c:if test="${sessionScope.loggedUser.role == 'OWNER'}">
						<a href="/owner/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
					</c:if>
					<c:if test="${sessionScope.loggedUser.role == 'RENTER'}">
						<a href="/renter/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
					</c:if>
					<a href="/logout" class="btn btn-outline-secondary btn-sm">Logout</a>
				</c:otherwise>
			</c:choose>
		</div>
	</nav>

	<div class="container mt-4 mb-5">

		<c:if test="${not empty message}">
			<div class="alert alert-info">${message}</div>
		</c:if>
		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<a href="/properties" class="text-decoration-none"><i class="fa-solid fa-arrow-left"></i> Back to properties</a>

		<div class="row g-4 mt-1">

			<!-- left side: image and description -->
			<div class="col-md-7">
				<img src="${property.imageUrl}" alt="property image" class="img-fluid rounded w-100"
					style="max-height: 420px; object-fit: cover;"
					onerror="this.src='https://via.placeholder.com/800x420?text=No+Image'">

				<div class="stat-card mt-4">
					<h5 class="page-title">About this property</h5>
					<p class="mb-0" style="white-space: pre-line;"><c:out value="${property.description}" /></p>
				</div>
			</div>

			<!-- right side: details and booking -->
			<div class="col-md-5">
				<div class="stat-card">
					<span class="badge-status status-${fn:toLowerCase(property.status)}">${property.status}</span>
					<h4 class="mt-2 mb-1"><c:out value="${property.title}" /></h4>
					<p class="text-muted">
						<i class="fa-solid fa-location-dot"></i> ${property.location}, ${property.city}, ${property.state}
					</p>

					<div class="rent-text">
						&#8377;<fmt:formatNumber value="${property.monthlyRent}" pattern="#,##0" />
						<small class="text-muted fs-6">/ month</small>
					</div>
					<p class="text-muted small">Security deposit: &#8377;<fmt:formatNumber value="${property.securityDeposit}" pattern="#,##0" /></p>

					<table class="table table-sm mb-3">
						<tr><td class="text-muted">Property Type</td><td>${property.propertyType}</td></tr>
						<tr><td class="text-muted">Rental Type</td><td>${property.rentalType}</td></tr>
						<tr><td class="text-muted">Bedrooms</td><td>${property.bedrooms}</td></tr>
						<tr><td class="text-muted">Bathrooms</td><td>${property.bathrooms}</td></tr>
						<tr><td class="text-muted">Area</td><td>${property.area} sq.ft</td></tr>
						<tr><td class="text-muted">Furnishing</td><td>${property.furnishedStatus}</td></tr>
						<tr><td class="text-muted">Available From</td><td>${property.availableFrom}</td></tr>
						<tr><td class="text-muted">Owner</td><td>${owner.fullName}</td></tr>
					</table>

					<!-- different buttons for different type of visitors -->
					<c:choose>

						<c:when test="${empty sessionScope.loggedUser}">
							<a href="/login" class="btn btn-green w-100">Login to book this property</a>
						</c:when>

						<c:when test="${sessionScope.loggedUser.role == 'RENTER'}">

							<c:if test="${property.status == 'AVAILABLE'}">
								<h6 class="page-title">Book this property</h6>
								<form action="/renter/book" method="post" id="bookingForm"
									data-rent="${property.monthlyRent}" data-deposit="${property.securityDeposit}">
									<input type="hidden" name="propertyId" value="${property.propertyId}">
									<div class="row">
										<div class="col-6 mb-2">
											<label class="form-label small">Move-in date</label>
											<input type="date" name="moveInDate" id="moveIn" class="form-control" min="${today}" required onchange="calculateTotal()">
										</div>
										<div class="col-6 mb-2">
											<label class="form-label small">Move-out date</label>
											<input type="date" name="moveOutDate" id="moveOut" class="form-control" min="${today}" required onchange="calculateTotal()">
										</div>
									</div>
									<p class="small text-muted mb-2" id="totalText">Select dates to see the total amount.</p>
									<button type="submit" class="btn btn-green w-100">Send Booking Request</button>
								</form>
							</c:if>

							<c:if test="${property.status != 'AVAILABLE'}">
								<div class="alert alert-warning mb-0">This property is not available for booking right now.</div>
							</c:if>

							<div class="d-flex gap-2 mt-3">
								<a href="/chat?propertyId=${property.propertyId}" class="btn btn-outline-success w-50"><i class="fa-solid fa-comment-dots"></i> Chat with owner</a>
								<c:if test="${saved}">
									<a href="/renter/saved-properties" class="btn btn-outline-secondary w-50"><i class="fa-solid fa-heart"></i> Saved</a>
								</c:if>
								<c:if test="${not saved}">
									<form action="/renter/save-property" method="post" class="w-50">
										<input type="hidden" name="propertyId" value="${property.propertyId}">
										<button type="submit" class="btn btn-outline-secondary w-100"><i class="fa-regular fa-heart"></i> Save</button>
									</form>
								</c:if>
							</div>
						</c:when>

						<c:otherwise>
							<div class="alert alert-secondary mb-0">Booking is available only for renter accounts.</div>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</div>
	</div>

	<script>
		// shows the total amount = rent for all months + security deposit
		function calculateTotal() {
			var moveIn = document.getElementById("moveIn").value;
			var moveOut = document.getElementById("moveOut").value;
			var text = document.getElementById("totalText");

			if (moveIn == "" || moveOut == "") {
				return;
			}

			var d1 = new Date(moveIn);
			var d2 = new Date(moveOut);
			if (d2 <= d1) {
				text.innerHTML = "Move-out date must be after move-in date.";
				return;
			}

			var months = (d2.getFullYear() - d1.getFullYear()) * 12 + (d2.getMonth() - d1.getMonth());
			if (d2.getDate() < d1.getDate()) {
				months--;
			}
			if (months < 1) {
				months = 1;
			}

			var form = document.getElementById("bookingForm");
			var rent = parseFloat(form.getAttribute("data-rent"));
			var deposit = parseFloat(form.getAttribute("data-deposit"));
			var total = rent * months + deposit;

			text.innerHTML = months + " month(s) rent + security deposit = <b>&#8377;" + total.toLocaleString("en-IN") + "</b>";
		}
	</script>
</body>
</html>
