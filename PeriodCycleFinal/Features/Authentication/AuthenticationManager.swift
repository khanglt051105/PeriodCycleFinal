//
//  AuthenticationManager.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/19/25.
//


import Foundation
import FirebaseAuth
import Combine

class AuthenticationManager: ObservableObject {
    @Published var userSession: FirebaseAuth.User?
    private var cancellables = Set<AnyCancellable>() // You would need to import Combine for this

    init() {
        // This listener automatically updates userSession when the auth state changes
        userSession = Auth.auth().currentUser
        
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.userSession = user
        }
    }

    func signUp(withEmail email: String, password newPassword: String, completion: @escaping (Error?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: newPassword) { _, error in
            completion(error)
        }
    }

    func login(withEmail email: String, password aPassword: String, completion: @escaping (Error?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: aPassword) { _, error in
            completion(error)
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("Error signing out: \(error.localizedDescription)")
        }
    }
}
