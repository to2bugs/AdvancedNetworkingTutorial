import Foundation
import Observation

@MainActor
@Observable
final class UserListViewModel {
	var loadingState: LoadingState<[User]> = .idle
	
	let service: UserServiceProtocol
	
	init(service: UserServiceProtocol) {
		self.service = service
	}

    func loadUsers() async {
		loadingState = .loading
		do {
			let users = try await service.fetchUsers()
			loadingState = users.isEmpty ? .empty : .loaded(users)
		} catch {
			loadingState = .error(error.localizedDescription)
			print("DEBUG: Failed to fetch users with Error: \(error)")
		}
    }

    func createUser(_ payload: CreateUserRequest) async {
		do {
			let newUser = try await service.createUser(payload)
			insertOrStartUsers(with: newUser)
		} catch {
			print("DEBUG: Failed to create user with Error: \(error)")
		}
    }

    func updateUser(id: Int, payload: UpdateUserRequest) async {
		do {
			let updatedUser = try await service.updateUser(
				id: id,
				payload: payload
			)
			replaceUserIfLoaded(with: updatedUser)
		} catch {
			print("DEBUG: Failed to update user with error: \(error)")
		}
    }
    
	///
	
	private func insertOrStartUsers(with user: User) {
		switch loadingState {
			case .loaded(var users):
				users.insert(user, at: 0)
				loadingState = .loaded(users)
			default:
				loadingState = .loaded([user])
		}
	}
	
	private func replaceUserIfLoaded(with user: User) {
		guard case .loaded(var users) = loadingState else {
			return
		}
		guard let index = users.firstIndex(where: { $0.id == user.id }) else {
			return
		}
		users[index] = user
		loadingState = .loaded(users)
	}
	
	private func removeUserIfLoaded(id: Int) {
		guard case .loaded(var users) = loadingState else {
			return
		}
		guard let index = users.firstIndex(where: { $0.id == id }) else {
			return
		}
		users.remove(at: index)
		loadingState = .loaded(users)
	}
}
