<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Available Properties</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
<link rel="stylesheet" href="/css/renter.css">
</head>
<body>

	<!-- this page is also opened by visitors, so sidebar is only for logged in renter -->
	<c:set var="isRenter" value="${sessionScope.loggedUser.role == 'RENTER'}" />

	<c:choose>
		<c:when test="${isRenter}">
			<jsp:include page="sidebar.jsp">
				<jsp:param name="active" value="properties" />
			</jsp:include>
		</c:when>
		<c:otherwise>
			<nav class="top-nav d-flex justify-content-between align-items-center">
				<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
				<div>
					<c:if test="${empty sessionScope.loggedUser}">
						<a href="/login" class="btn btn-outline-secondary btn-sm">Login</a>
						<a href="/register" class="btn btn-green btn-sm">Register</a>
					</c:if>
					<c:if test="${not empty sessionScope.loggedUser}">
						<a href="${sessionScope.loggedUser.role == 'ADMIN' ? '/admin/dashboard' : '/owner/dashboard'}" class="btn btn-green btn-sm">Dashboard</a>
					</c:if>
				</div>
			</nav>
		</c:otherwise>
	</c:choose>

	<div class="${isRenter ? 'main-content' : 'container mt-4'}">

		<h3 class="page-title">Available Properties</h3>
		<p class="text-muted">Find a place that fits your needs and budget.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-info">${message}</div>
		</c:if>

		<div class="count-banner">
			<i class="fa-solid fa-circle-info"></i> Showing ${properties.size()} available properties
		</div>

		<!-- filter by type -->
		<div class="filter-bar">
			<b><i class="fa-solid fa-filter"></i> Filter by type:</b>
			<a href="/properties?type=All" class="${selectedType == 'All' ? 'selected' : ''}">All</a>
			<a href="/properties?type=Villa" class="${selectedType == 'Villa' ? 'selected' : ''}">Villa</a>
			<a href="/properties?type=House" class="${selectedType == 'House' ? 'selected' : ''}">House</a>
			<a href="/properties?type=Apartment" class="${selectedType == 'Apartment' ? 'selected' : ''}">Apartment</a>
			<a href="/properties?type=Studio" class="${selectedType == 'Studio' ? 'selected' : ''}">Studio</a>
		</div>

		<c:if test="${empty properties}">
			<div class="alert alert-warning">No properties found.</div>
		</c:if>

		<div class="row g-4">
			<c:forEach var="p" items="${properties}">
				<div class="col-md-6 col-xl-3">
					<div class="property-card">
						<img src="${p.imageUrl}" alt="property image" onerror="this.src='https://via.placeholder.com/400x250?text=No+Image'">
						<div class="card-body">
							<span class="badge-status status-available">${p.status}</span>
							<h6 class="mt-2">${p.title}</h6>
							<p class="text-muted small mb-1">
								<i class="fa-solid fa-location-dot"></i> ${p.location}, ${p.city}
							</p>
							<div class="rent-text">
								&#8377;<fmt:formatNumber value="${p.monthlyRent}" pattern="#,##0" />
								<small class="text-muted fs-6">/ month</small>
							</div>
							<p class="small text-muted my-2">
								${p.bedrooms} Bed &nbsp; ${p.bathrooms} Bath &nbsp; ${p.area} sq.ft
							</p>
							<span class="tag">${p.propertyType}</span>
							<span class="tag">${p.furnishedStatus}</span>

							<div class="d-flex justify-content-between align-items-center mt-3">
								<a href="/property/${p.propertyId}" class="btn btn-outline-success btn-sm">View Details</a>

								<div class="d-flex align-items-center">
									<c:if test="${isRenter}">
										<form action="/renter/save-property" method="post" class="d-inline">
											<input type="hidden" name="propertyId" value="${p.propertyId}">
											<button type="submit" class="heart-btn" title="Save property"><i class="fa-regular fa-heart"></i></button>
										</form>
									</c:if>
									<a href="/chat?propertyId=${p.propertyId}" class="text-secondary ms-2" title="Chat with owner"><i class="fa-solid fa-comment-dots"></i></a>
								</div>
							</div>
						</div>
					</div>
				</div>
			</c:forEach>
		</div>
	</div>

</body>
</html>
