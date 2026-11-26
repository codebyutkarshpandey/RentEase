<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Manage Properties</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="properties" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Manage Properties</h3>
		<p class="text-muted">Hide a listing to remove it from the renter's search. Hidden listings can be shown again.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-success">${message}</div>
		</c:if>
		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<table class="table table-striped bg-white align-middle">
			<thead>
				<tr>
					<th>ID</th>
					<th>Title</th>
					<th>Owner</th>
					<th>Location</th>
					<th>Type</th>
					<th>Rent</th>
					<th>Status</th>
					<th>Action</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach var="p" items="${properties}">
					<tr>
						<td>${p.propertyId}</td>
						<td><a href="/property/${p.propertyId}"><c:out value="${p.title}" /></a></td>
						<td>${p.ownerName}</td>
						<td>${p.location}, ${p.city}</td>
						<td>${p.propertyType}</td>
						<td>&#8377;<fmt:formatNumber value="${p.monthlyRent}" pattern="#,##0" /></td>
						<td><span class="badge-status status-${fn:toLowerCase(p.status)}">${p.status}</span></td>
						<td>
							<c:if test="${p.status == 'AVAILABLE' || p.status == 'INACTIVE'}">
								<form action="/admin/toggle-property" method="post">
									<input type="hidden" name="propertyId" value="${p.propertyId}">
									<button type="submit" class="btn btn-outline-secondary btn-sm">
										${p.status == 'AVAILABLE' ? 'Hide' : 'Show'}
									</button>
								</form>
							</c:if>
						</td>
					</tr>
				</c:forEach>
			</tbody>
		</table>
	</div>

</body>
</html>
