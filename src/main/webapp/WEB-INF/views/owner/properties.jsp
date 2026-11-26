<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - My Properties</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="properties" />
	</jsp:include>

	<div class="main-content">
		<div class="d-flex justify-content-between align-items-center">
			<div>
				<h3 class="page-title mb-0">My Properties</h3>
				<p class="text-muted">All the properties you have listed on RentEase.</p>
			</div>
			<a href="/owner/add-property" class="btn btn-green"><i class="fa-solid fa-plus"></i> Add New Property</a>
		</div>

		<c:if test="${empty properties}">
			<div class="alert alert-warning">You don't have any properties listed yet.</div>
		</c:if>

		<c:if test="${not empty properties}">
			<div class="count-banner alert alert-info">You have listed ${properties.size()} properties</div>
		</c:if>

		<div class="row g-4">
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
							<p class="small text-muted my-2">
								${p.bedrooms} Bed &nbsp; ${p.bathrooms} Bath &nbsp; ${p.area} sq.ft
							</p>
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
