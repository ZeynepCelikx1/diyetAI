//
//  CategorySelectionView.swift
//  BitirmeProjesi
//
//  Created by ZEYNEP ÇELİK on 24.10.2025.
//
import SwiftUI

struct DietCategory: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
}

let allCategories: [DietCategory] = [
    DietCategory(name: "Şeker Hastalığı (Diyabet)", icon: "pills.fill", color: Color.red),
    DietCategory(name: "Gluten Hassasiyeti (Çölyak)", icon: "fork.knife.circle.fill", color: Color.orange),
    DietCategory(name: "Sağlıklı Beslenme", icon: "heart.fill", color: Color.pink),
    DietCategory(name: "Kilo Verme", icon: "figure.walk", color: Color.green),
    DietCategory(name: "Kilo Alma", icon: "arrow.up.right.circle.fill", color: Color.blue),
    DietCategory(name: "Laktoz İntoleransı", icon: "allergens.fill", color: Color.teal),
    DietCategory(name: "Vejetaryen", icon: "carrot.fill", color: Color.brown)
]


struct CategorySelectionView: View {
    @StateObject var data = HealthData()
    @State private var isCategorySelected: Bool = false
    @State private var selectedCategory: DietCategory? = nil

    let columns = [GridItem(.flexible()),GridItem(.flexible())]

    var body: some View {
        NavigationView{
            ScrollView{
                VStack(alignment: .leading, spacing: 20){
                    Text("Merhaba")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.purple.opacity(0.8))
                        .padding(.top, 20)

                    Text("Lütfen size en uygun beslenme hedefini seçiniz.")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    NavigationLink(destination: HomeView(data: data), isActive: $isCategorySelected) {
                        EmptyView()
                    }
                    LazyVGrid(columns: columns, spacing: 15){
                        ForEach(allCategories) { category in
                            CategoryCard(category:category){
                                selectedCategory = category
                                isCategorySelected = true
                            }
                            
                        }
                    }
                    .padding(.top, 10)
                    Spacer()
                }
                .padding(.horizontal)
            }
            .navigationTitle("Hedef Seçimi")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(.systemGray6).ignoresSafeArea())
        }
    }
}

struct CategoryCard: View {
    let category: DietCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action){
            VStack(spacing: 15){
                Image(systemName: category.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.white)
                    .padding(20)
                    .background(category.color.opacity(0.85))
                    .clipShape(Circle())
                Text(category.name)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
            }
            .frame(height: 150)
            .frame(maxWidth: .infinity)
            .padding(10)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: category.color.opacity(0.2), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
}



#Preview {
    CategorySelectionView()
}

