<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Create Lease Agreement</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="bookings" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Create Lease Agreement</h3>
		<p class="text-muted">Fill the lease details. The renter will get it in his Lease Agreements page and has to accept it.</p>

		<c:if test="${not empty error}">
			<div class="alert alert-danger">${error}</div>
		</c:if>

		<div class="stat-card mb-3">
			<b>${booking.propertyTitle}</b><br>
			<span class="text-muted small"><i class="fa-solid fa-location-dot"></i> ${booking.propertyLocation}</span><br>
			<!-- ownerName has the renter details in this booking object -->
			<span class="small">Renter: <b>${booking.ownerName}</b> &nbsp; <i class="fa-solid fa-phone"></i> ${booking.ownerPhone}</span>
		</div>

		<div class="stat-card">
			<form action="/owner/create-lease" method="post">
				<input type="hidden" name="bookingId" value="${booking.bookingId}">

				<div class="row">
					<div class="col-md-3 mb-3">
						<label class="form-label">Lease Start Date</label>
						<input type="date" name="leaseStartDate" class="form-control" value="${booking.moveInDate}" required>
					</div>
					<div class="col-md-3 mb-3">
						<label class="form-label">Lease End Date</label>
						<input type="date" name="leaseEndDate" class="form-control" value="${booking.moveOutDate}" required>
					</div>
					<div class="col-md-3 mb-3">
						<label class="form-label">Monthly Rent</label>
						<input type="number" name="monthlyRent" class="form-control" min="0" step="0.01" value="${property.monthlyRent}" required>
					</div>
					<div class="col-md-3 mb-3">
						<label class="form-label">Security Deposit</label>
						<input type="number" name="securityDeposit" class="form-control" min="0" step="0.01" value="${property.securityDeposit}" required>
					</div>
				</div>

				<div class="mb-3">
					<label class="form-label">Terms and Conditions</label>
					<textarea name="terms" class="form-control" rows="7" required>1. The renter will pay the monthly rent on or before the 5th of every month.
2. The security deposit is refundable at the end of the lease after checking the damages.
3. The renter will keep the property clean and will not sublet it to anyone.
4. Both owner and renter should give 30 days notice before ending the lease.
5. Electricity, water and maintenance bills will be paid by the renter.</textarea>
				</div>

				<button type="submit" class="btn btn-green">Create Lease Agreement</button>
				<a href="/owner/bookings" class="btn btn-outline-secondary">Cancel</a>
			</form>
		</div>
	</div>

</body>
</html>
