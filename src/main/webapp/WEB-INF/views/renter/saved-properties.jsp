<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Saved Properties</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
<link rel="stylesheet" href="/css/renter.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="saved" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Saved Properties</h3>
		<p class="text-muted">Properties you have saved for later.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-info">${message}</div>
		</c:if>

		<c:if test="${empty properties}">
			<div class="alert alert-warning">
				You have not saved any property yet. <a href="/renter/properties">Browse properties</a>
			</div>
		</c:if>

		<div class="row g-4">
			<c:forEach var="p" items="${properties}">
				<div class="col-md-6 col-xl-3">
					<div class="property-card">
						<img src="${p.imageUrl}" alt="property image" onerror="this.src='https://via.placeholder.com/400x250?text=No+Image'">
						<div class="card-body">
							<h6>${p.title}</h6>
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
								<div>
									<a href="/property/${p.propertyId}" class="btn btn-outline-success btn-sm">Details</a>
									<a href="/chat?propertyId=${p.propertyId}" class="btn btn-outline-secondary btn-sm">Chat</a>
								</div>
								<form action="/renter/remove-saved-property" method="post">
									<input type="hidden" name="propertyId" value="${p.propertyId}">
									<button type="submit" class="btn btn-outline-danger btn-sm">Remove</button>
								</form>
							</div>
						</div>
					</div>
				</div>
			</c:forEach>
		</div>
	</div>

</body>
</html>
