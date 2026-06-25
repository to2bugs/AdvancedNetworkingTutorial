import Foundation
import Observation

@MainActor
@Observable
final class UserListViewModel {
    var users: [User] = []
	let service: UserServiceProtocol
	
	init(service: UserServiceProtocol) {
		self.service = service
	}

    func loadUsers() async {
		do {
			self.users = try await service.fetchUsers()
		} catch {
			print("DEBUG: Failed to fetch users with Error: \(error)")
		}
    }

    func createUser(_ payload: CreateUserRequest) async {
		do {
			let newUser = try await service.createUser(payload)
			users.insert(newUser, at: 0)
		} catch {
			print("DEBUG: Failed to create user with Error: \(error)")
		}
    }

    func updateUser(id: Int, payload: UpdateUserRequest) async {
		guard let index = users.firstIndex(where: { user in
			user.id == id
		}) else {
			return
		}
		
		do {
			let updatedUser = try await service.updateUser(
				id: id,
				payload: payload
			)
			
			users[index] = updatedUser
		} catch {
			print("DEBUG: Failed to update user with error: \(error)")
		}
    }
    
}
