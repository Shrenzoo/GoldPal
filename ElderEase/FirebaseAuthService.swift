//
//  FirebaseAuth.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 12/4/25.
//
import Foundation
import FirebaseAuth

class FirebaseAuthService {
    
    static let shared = FirebaseAuthService()
    
    private init() {}
    
    // MARK: - Sign Up
    func signUp(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            if let user = result?.user {
                completion(.success(user))
            }
        }
    }
    
    // MARK: - Login
    func login(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            if let user = result?.user {
                completion(.success(user))
            }
        }
    }
    
    // MARK: - Log Out
    func signOut() {
        try? Auth.auth().signOut()
    }
}

