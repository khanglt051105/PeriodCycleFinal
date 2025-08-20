//
//  AuthenticationView.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/19/25.
//


import SwiftUI

struct AuthenticationView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLoginMode = true
    @State private var errorMessage: String?
    
    // We will get the auth manager from the environment
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text(isLoginMode ? "Welcome Back" : "Create Account")
                .font(.largeTitle).bold()
                .foregroundColor(.pink)

            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.1), radius: 5)

            SecureField("Password", text: $password)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.1), radius: 5)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            Button(action: handleAction) {
                Text(isLoginMode ? "Log In" : "Sign Up")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.pink)
                    .cornerRadius(12)
            }
            .padding(.top)
            
            Button(action: { isLoginMode.toggle() }) {
                Text(isLoginMode ? "Don't have an account? Sign Up" : "Already have an account? Log In")
                    .font(.subheadline)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(red: 1.0, green: 0.96, blue: 0.97).ignoresSafeArea())
    }
    
    private func handleAction() {
        if isLoginMode {
            authManager.login(withEmail: email, password: password) { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                }
            }
        } else {
            authManager.signUp(withEmail: email, password: password) { error in
                if let error = error {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}