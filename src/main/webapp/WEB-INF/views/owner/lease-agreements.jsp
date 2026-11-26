<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Lease Agreements</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="leases" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Lease Agreements</h3>
		<p class="text-muted">Agreements for your rented-out properties.</p>

		<c:if test="${not empty message}">
			<div class="alert alert-success">${message}</div>
		</c:if>
		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<c:if test="${empty leases}">
			<div class="alert alert-warning">No lease agreements yet.</div>
		</c:if>

		<c:forEach var="l" items="${leases}">
			<div class="record-card">
				<div class="info">
					<div class="d-flex justify-content-between">
						<div>
							<span class="label-small">Agreement No. ${l.agreementNumber}</span>
							<h6 class="mb-0">${l.propertyTitle}</h6>
						</div>
						<span class="badge-status status-${fn:toLowerCase(l.agreementStatus)}">${l.agreementStatus}</span>
					</div>
					<p class="text-muted small mb-2">
						<i class="fa-solid fa-location-dot"></i> ${l.propertyLocation}
					</p>
					<div class="row small">
						<div class="col-4"><span class="label-small">Lease Period</span><br>${l.leaseStartDate} to ${l.leaseEndDate}</div>
						<div class="col-4"><span class="label-small">Monthly Rent</span><br>
							<b>$<fmt:formatNumber value="${l.monthlyRent}" pattern="#,##0" /></b></div>
						<div class="col-4"><span class="label-small">Security Deposit</span><br>
							<b>$<fmt:formatNumber value="${l.securityDeposit}" pattern="#,##0" /></b></div>
					</div>
					<p class="small mt-2 mb-1" style="white-space: pre-line;"><b>Terms:</b> <c:out value="${l.terms}" /></p>
					<hr class="my-2">
					<!-- ownerName and ownerPhone hold the renter details here -->
					<span class="small"><i class="fa-solid fa-user"></i> Renter: <b>${l.ownerName}</b>
						&nbsp; <i class="fa-solid fa-phone"></i> ${l.ownerPhone}</span>

					<c:if test="${l.agreementStatus == 'PENDING'}">
						<span class="small text-muted float-end">Waiting for the renter to accept</span>
					</c:if>
					<c:if test="${l.agreementStatus == 'ACTIVE'}">
						<form action="/owner/terminate-lease" method="post" class="d-inline float-end"
							onsubmit="return confirm('Terminate this lease? The property will become available again.');">
							<input type="hidden" name="leaseId" value="${l.leaseId}">
							<button type="submit" class="btn btn-outline-danger btn-sm">Terminate Lease</button>
						</form>
					</c:if>
				</div>
			</div>
		</c:forEach>
	</div>

</body>
</html>
