import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @State private var showResetAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    DatePicker(
                        "目标睡觉时间",
                        selection: Binding(
                            get: { viewModel.settings.targetBedtime },
                            set: { viewModel.updateBedtime($0) }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .foregroundColor(Theme.Colors.textPrimary)
                    
                    DatePicker(
                        "目标起床时间",
                        selection: Binding(
                            get: { viewModel.settings.targetWakeTime },
                            set: { viewModel.updateWakeTime($0) }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    .foregroundColor(Theme.Colors.textPrimary)
                } header: {
                    Text("睡眠目标")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .listRowBackground(Theme.Colors.secondary)
                
                Section {
                    Toggle("开启提醒", isOn: Binding(
                        get: { viewModel.settings.notificationsEnabled },
                        set: { viewModel.updateNotificationsEnabled($0) }
                    ))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .tint(Theme.Colors.accent)
                    
                    Picker("提前提醒时间", selection: Binding(
                        get: { viewModel.settings.reminderMinutesBefore },
                        set: { viewModel.updateReminderMinutes($0) }
                    )) {
                        Text("15 分钟").tag(15)
                        Text("30 分钟").tag(30)
                        Text("45 分钟").tag(45)
                        Text("60 分钟").tag(60)
                    }
                    .foregroundColor(Theme.Colors.textPrimary)
                } header: {
                    Text("提醒设置")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .listRowBackground(Theme.Colors.secondary)
                
                Section {
                    Button {
                        Task { await viewModel.requestHealthKitAuthorization() }
                    } label: {
                        HStack {
                            Image(systemName: "heart.fill")
                                .foregroundColor(Theme.Colors.warning)
                            Text("健康数据授权")
                                .foregroundColor(Theme.Colors.textPrimary)
                            Spacer()
                            Text(viewModel.healthKitService.isAuthorized ? "已授权" : "未授权")
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Button {
                        Task { await viewModel.requestScreenTimeAuthorization() }
                    } label: {
                        HStack {
                            Image(systemName: "hourglass")
                                .foregroundColor(Theme.Colors.accent)
                            Text("屏幕时间授权")
                                .foregroundColor(Theme.Colors.textPrimary)
                            Spacer()
                            Text(viewModel.screenTimeService.isAuthorized ? "已授权" : "未授权")
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    
                    Button {
                        Task { await viewModel.requestNotificationAuthorization() }
                    } label: {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(Theme.Colors.success)
                            Text("通知授权")
                                .foregroundColor(Theme.Colors.textPrimary)
                            Spacer()
                            Text(viewModel.notificationService.isAuthorized ? "已授权" : "未授权")
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                } header: {
                    Text("权限管理")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .listRowBackground(Theme.Colors.secondary)
                
                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("重置所有设置")
                        }
                    }
                } header: {
                    Text("其他")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .listRowBackground(Theme.Colors.secondary)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.Colors.primary)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Theme.Colors.primary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("重置设置", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) { }
                Button("重置", role: .destructive) {
                    viewModel.settingsStore.reset()
                }
            } message: {
                Text("确定要重置所有设置为默认值吗？")
            }
            .task {
                await viewModel.checkAllPermissions()
            }
        }
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}
