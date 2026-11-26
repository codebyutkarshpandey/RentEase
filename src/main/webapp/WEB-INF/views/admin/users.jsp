<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Manage Users</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="users" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Manage Users</h3>
		<p class="text-muted">All registered users of RentEase.</p>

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
					<th>Name</th>
					<th>Email</th>
					<th>Phone</th>
					<th>Role</th>
					<th>Action</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach var="u" items="${users}">
					<tr>
						<td>${u.userId}</td>
						<td><c:out value="${u.fullName}" /></td>
						<td><c:out value="${u.email}" /></td>
						<td>${u.phone}</td>
						<td><span class="tag">${u.role}</span></td>
						<td>
							<c:if test="${u.role != 'ADMIN'}">
								<form action="/admin/delete-user" method="post"
									onsubmit="return confirm('Delete this user?');">
									<input type="hidden" name="userId" value="${u.userId}">
									<button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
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
