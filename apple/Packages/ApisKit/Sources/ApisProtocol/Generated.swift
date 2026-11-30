// 생성된 파일이다. 손으로 고치지 않는다.
// 원본: packages/protocol/src/messages.ts
// 다시 만들기: apple/Tools/protocol-gen/generate.sh

import Foundation

public struct WSHelloMessageProducer: Codable, Sendable, Equatable {
    public var serverId: String
    public var sourceId: String

    public init(serverId: String, sourceId: String) {
        self.serverId = serverId
        self.sourceId = sourceId
    }
}

public struct WSHelloMessageAuthPassword: Codable, Sendable, Equatable {
    public var kind: String = "password"
    public var password: String

    public init(password: String) {
        self.password = password
    }
}

public struct WSHelloMessageAuthLocalCredential: Codable, Sendable, Equatable {
    public var kind: String = "localCredential"
    public var token: String

    public init(token: String) {
        self.token = token
    }
}

public enum WSHelloMessageAuth: Codable, Sendable, Equatable {
    case password(WSHelloMessageAuthPassword)
    case localCredential(WSHelloMessageAuthLocalCredential)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "password":
            if let v = try? WSHelloMessageAuthPassword(from: decoder) { self = .password(v) } else { self = .unrecognized(raw) }
        case "localCredential":
            if let v = try? WSHelloMessageAuthLocalCredential(from: decoder) { self = .localCredential(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .password(let v): try v.encode(to: encoder)
        case .localCredential(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WSHelloMessageCapabilitiesBrowserHost: Codable, Sendable, Equatable {
    public var supportedCommands: [String]
    public var hostKind: String?
    public var label: String?
    public var instanceId: String?

    public init(supportedCommands: [String], hostKind: String? = nil, label: String? = nil, instanceId: String? = nil) {
        self.supportedCommands = supportedCommands
        self.hostKind = hostKind
        self.label = label
        self.instanceId = instanceId
    }
}

public struct WSHelloMessageCapabilities: Codable, Sendable, Equatable {
    public var voice: Bool?
    public var hello_rejection: Bool?
    public var pushNotifications: Bool?
    public var explicit_event_subscriptions: Bool?
    public var all_providers: Bool?
    public var reasoning_merge_enum: Bool?
    public var selective_agent_timeline: Bool?
    public var custom_mode_icons: Bool?
    public var terminal_reflowable_snapshot: Bool?
    public var provider_subagents: Bool?
    public var project_updates: Bool?
    public var compact_provider_snapshots: Bool?
    public var provider_snapshot_references: Bool?
    public var timeline_replacement_invalidation: Bool?
    public var timeline_notifications: Bool?
    public var background_agents: Bool?
    public var browser_host: WSHelloMessageCapabilitiesBrowserHost?

    public init(voice: Bool? = nil, hello_rejection: Bool? = nil, pushNotifications: Bool? = nil, explicit_event_subscriptions: Bool? = nil, all_providers: Bool? = nil, reasoning_merge_enum: Bool? = nil, selective_agent_timeline: Bool? = nil, custom_mode_icons: Bool? = nil, terminal_reflowable_snapshot: Bool? = nil, provider_subagents: Bool? = nil, project_updates: Bool? = nil, compact_provider_snapshots: Bool? = nil, provider_snapshot_references: Bool? = nil, timeline_replacement_invalidation: Bool? = nil, timeline_notifications: Bool? = nil, background_agents: Bool? = nil, browser_host: WSHelloMessageCapabilitiesBrowserHost? = nil) {
        self.voice = voice
        self.hello_rejection = hello_rejection
        self.pushNotifications = pushNotifications
        self.explicit_event_subscriptions = explicit_event_subscriptions
        self.all_providers = all_providers
        self.reasoning_merge_enum = reasoning_merge_enum
        self.selective_agent_timeline = selective_agent_timeline
        self.custom_mode_icons = custom_mode_icons
        self.terminal_reflowable_snapshot = terminal_reflowable_snapshot
        self.provider_subagents = provider_subagents
        self.project_updates = project_updates
        self.compact_provider_snapshots = compact_provider_snapshots
        self.provider_snapshot_references = provider_snapshot_references
        self.timeline_replacement_invalidation = timeline_replacement_invalidation
        self.timeline_notifications = timeline_notifications
        self.background_agents = background_agents
        self.browser_host = browser_host
    }
}

public struct WSHelloMessage: Codable, Sendable, Equatable {
    public var type: String = "hello"
    public var sessionPermissions: [String]?
    public var routed: Bool?
    public var producer: WSHelloMessageProducer?
    public var clientId: String
    public var clientType: String
    public var protocolVersion: Int
    public var auth: WSHelloMessageAuth?
    public var appVersion: String?
    public var capabilities: WSHelloMessageCapabilities?

    public init(sessionPermissions: [String]? = nil, routed: Bool? = nil, producer: WSHelloMessageProducer? = nil, clientId: String, clientType: String, protocolVersion: Int, auth: WSHelloMessageAuth? = nil, appVersion: String? = nil, capabilities: WSHelloMessageCapabilities? = nil) {
        self.sessionPermissions = sessionPermissions
        self.routed = routed
        self.producer = producer
        self.clientId = clientId
        self.clientType = clientType
        self.protocolVersion = protocolVersion
        self.auth = auth
        self.appVersion = appVersion
        self.capabilities = capabilities
    }
}

public struct WSHelloRejectedMessage: Codable, Sendable, Equatable {
    public var type: String = "hello.rejected"
    public var reason: String
    public var accepts: [String]

    public init(reason: String, accepts: [String]) {
        self.reason = reason
        self.accepts = accepts
    }
}

public struct RpcErrorMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var requestType: String?
    public var error: String
    public var code: String?

    public init(requestId: String, requestType: String? = nil, error: String, code: String? = nil) {
        self.requestId = requestId
        self.requestType = requestType
        self.error = error
        self.code = code
    }
}

public struct RpcErrorMessage: Codable, Sendable, Equatable {
    public var type: String = "rpc_error"
    public var payload: RpcErrorMessagePayload

    public init(payload: RpcErrorMessagePayload) {
        self.payload = payload
    }
}

public struct ServerInfoStatusPayloadFeatures: Codable, Sendable, Equatable {
    public var agentRequestReceipts: Bool?
    public var workspaceRequestReceipts: Bool?
    public var creationLifecycle: Bool?
    public var hubAgentRpc: Bool?
    public var internalAgents: Bool?
    public var internalWorkspaces: Bool?
    public var backgroundWorkspaces: Bool?
    public var backgroundAgents: Bool?
    public var providersSnapshot: Bool?
    public var connectedHosts: Bool?
    public var hostMultiplexing: Bool?
    public var usageSetting: Bool?
    public var usageSources: Bool?
    public var providerInstallation: Bool?
    public var providersSnapshotCwd: Bool?
    public var directorySync: Bool?
    public var workspaceLabels: Bool?
    public var terminalCollection: Bool?
    public var workspaceBaseBranch: Bool?
    public var checkoutWorktreeList: Bool?
    public var worktreeRefActions: Bool?
    public var workspaceSetupRun: Bool?
    public var workspaceTerminals: Bool?
    public var checkoutForgeSetAutoMerge: Bool?
    public var checkoutGithubSetAutoMerge: Bool?
    public var githubCheckDetails: Bool?
    public var forgeCheckDetails: Bool?
    public var forgeSearch: Bool?
    public var daemonStatusRpc: Bool?
    public var tailscale: Bool?
    public var daemonConfigReload: Bool?
    public var speechSettings: Bool?
    public var relayConfig: Bool?
    public var pushTokenRevocation: Bool?
    public var pushNotificationPreferences: Bool?
    public var plugins: Bool?
    public var pluginManagement: Bool?
    public var pluginLogs: Bool?
    public var pluginGitManagement: Bool?
    public var pluginSourceInstallation: Bool?
    public var pluginSourceUpdates: Bool?
    public var pluginRegistry: Bool?
    public var pluginThemes: Bool?
    public var pluginSettings: Bool?
    public var pluginTimelineItems: Bool?
    public var pluginSubscriptions: Bool?
    public var pluginNotifications: Bool?
    public var skillManagement: Bool?
    public var idleRuntimeCleanupSetting: Bool?
    public var resumeOnStartupSetting: Bool?
    public var metadataGenerationInstructions: Bool?
    public var terminalRestoreModes: Bool?
    public var terminalInputModeReplay: Bool?
    public var terminalSizeOwnership: Bool?
    public var terminalGraphemeWidths: Bool?
    public var rewind: Bool?
    public var agentTimelinePromptIndex: Bool?
    public var agentHistorySearch: Bool?
    public var checkoutRefresh: Bool?
    public var workspaceMultiplicity: Bool?
    public var projectRemove: Bool?
    public var projectAdd: Bool?
    public var worktreeRestore: Bool?
    public var workspaceRecovery: Bool?
    public var workspaceArchiveUndo: Bool?
    public var workspaceFileEditing: Bool?
    public var fileByteWrites: Bool?
    public var providerUsageList: Bool?
    public var agentDetach: Bool?
    public var agentThinkingUpdate: Bool?
    public var daemonDiagnostics: Bool?
    public var daemonSelfUpdate: Bool?
    public var terminalsSurviveRestart: Bool?
    public var agentForkContext: Bool?
    public var agentForkContextCursor: Bool?
    public var providerSubagents: Bool?
    public var agentBackgroundWork: Bool?
    public var agentBackgroundWorkStop: Bool?
    public var projectedSubagentTimeline: Bool?
    public var wholeTurnTimeline: Bool?
    public var providerSubagentNesting: Bool?
    public var workspacePinning: Bool?
    public var workspaceMarkUnread: Bool?
    public var hubRelationship: Bool?
    public var relayProtectedSecurity: Bool?
    public var projectGithubClone: Bool?
    public var workspaceGithubRepositorySearch: Bool?
    public var projectCreateDirectory: Bool?
    public var projectList: Bool?
    public var projectSuggestions: Bool?
    public var commitsList: Bool?
    public var commitBaseClassification: Bool?
    public var providerRemoval: Bool?
    public var hopliteProvider: Bool?
    public var fxProvider: Bool?
    public var gooseProvider: Bool?
    public var hermesProvider: Bool?
    public var importSessionWorkspaceTarget: Bool?
    public var importSessionSearch: Bool?
    public var forgeProviders: Bool?
    public var selectiveAgentTimeline: Bool?
    public var timelineFreshnessCheck: Bool?
    public var explicitEventSubscriptions: Bool?
    public var ownedSubscriptions: Bool?
    public var providerOptionControls: Bool?
    public var entityMetadata: Bool?
    public var diffSubscription: Bool?
    public var binaryChunkingV1: Bool?
    public var workspaceSetupObservation: Bool?
    public var workspaceSortTimes: Bool?
    public var canonicalSubmittedPrompts: Bool?
    public var agentMessageProvenance: Bool?
    public var agentMessageBatching: Bool?
    public var agentActiveTurnBehaviors: Bool?
    public var agentTurnIdentity: Bool?
    public var stableProjectIdentity: Bool?
    public var workspaceScriptManagement: Bool?
    public var projectCustomIcon: Bool?
    public var fsEntryOps: Bool?
    public var fsEntryDuplicate: Bool?
    public var checkoutDiscardChanges: Bool?
    public var checkoutDiffAll: Bool?
    public var agentProfiles: Bool?
    public var agentConfigApply: Bool?
    public var networkTunnel: Bool?

    enum CodingKeys: String, CodingKey {
        case agentRequestReceipts
        case workspaceRequestReceipts
        case creationLifecycle
        case hubAgentRpc
        case internalAgents
        case internalWorkspaces
        case backgroundWorkspaces
        case backgroundAgents
        case providersSnapshot
        case connectedHosts
        case hostMultiplexing
        case usageSetting
        case usageSources
        case providerInstallation
        case providersSnapshotCwd
        case directorySync
        case workspaceLabels
        case terminalCollection
        case workspaceBaseBranch
        case checkoutWorktreeList
        case worktreeRefActions
        case workspaceSetupRun
        case workspaceTerminals
        case checkoutForgeSetAutoMerge
        case checkoutGithubSetAutoMerge
        case githubCheckDetails
        case forgeCheckDetails
        case forgeSearch
        case daemonStatusRpc
        case tailscale
        case daemonConfigReload
        case speechSettings
        case relayConfig
        case pushTokenRevocation
        case pushNotificationPreferences
        case plugins
        case pluginManagement
        case pluginLogs
        case pluginGitManagement
        case pluginSourceInstallation
        case pluginSourceUpdates
        case pluginRegistry
        case pluginThemes
        case pluginSettings
        case pluginTimelineItems
        case pluginSubscriptions
        case pluginNotifications
        case skillManagement
        case idleRuntimeCleanupSetting
        case resumeOnStartupSetting
        case metadataGenerationInstructions
        case terminalRestoreModes = "terminal-restore-modes"
        case terminalInputModeReplay = "terminal-input-mode-replay"
        case terminalSizeOwnership = "terminal-size-ownership"
        case terminalGraphemeWidths = "terminal-grapheme-widths"
        case rewind
        case agentTimelinePromptIndex
        case agentHistorySearch
        case checkoutRefresh
        case workspaceMultiplicity
        case projectRemove
        case projectAdd
        case worktreeRestore
        case workspaceRecovery
        case workspaceArchiveUndo
        case workspaceFileEditing
        case fileByteWrites
        case providerUsageList
        case agentDetach
        case agentThinkingUpdate
        case daemonDiagnostics
        case daemonSelfUpdate
        case terminalsSurviveRestart
        case agentForkContext
        case agentForkContextCursor
        case providerSubagents
        case agentBackgroundWork
        case agentBackgroundWorkStop
        case projectedSubagentTimeline
        case wholeTurnTimeline
        case providerSubagentNesting
        case workspacePinning
        case workspaceMarkUnread
        case hubRelationship
        case relayProtectedSecurity
        case projectGithubClone
        case workspaceGithubRepositorySearch
        case projectCreateDirectory
        case projectList
        case projectSuggestions
        case commitsList
        case commitBaseClassification
        case providerRemoval
        case hopliteProvider
        case fxProvider
        case gooseProvider
        case hermesProvider
        case importSessionWorkspaceTarget
        case importSessionSearch
        case forgeProviders
        case selectiveAgentTimeline
        case timelineFreshnessCheck
        case explicitEventSubscriptions
        case ownedSubscriptions
        case providerOptionControls
        case entityMetadata
        case diffSubscription
        case binaryChunkingV1
        case workspaceSetupObservation
        case workspaceSortTimes
        case canonicalSubmittedPrompts
        case agentMessageProvenance
        case agentMessageBatching
        case agentActiveTurnBehaviors
        case agentTurnIdentity
        case stableProjectIdentity
        case workspaceScriptManagement
        case projectCustomIcon
        case fsEntryOps
        case fsEntryDuplicate
        case checkoutDiscardChanges
        case checkoutDiffAll
        case agentProfiles
        case agentConfigApply
        case networkTunnel
    }

    public init(agentRequestReceipts: Bool? = nil, workspaceRequestReceipts: Bool? = nil, creationLifecycle: Bool? = nil, hubAgentRpc: Bool? = nil, internalAgents: Bool? = nil, internalWorkspaces: Bool? = nil, backgroundWorkspaces: Bool? = nil, backgroundAgents: Bool? = nil, providersSnapshot: Bool? = nil, connectedHosts: Bool? = nil, hostMultiplexing: Bool? = nil, usageSetting: Bool? = nil, usageSources: Bool? = nil, providerInstallation: Bool? = nil, providersSnapshotCwd: Bool? = nil, directorySync: Bool? = nil, workspaceLabels: Bool? = nil, terminalCollection: Bool? = nil, workspaceBaseBranch: Bool? = nil, checkoutWorktreeList: Bool? = nil, worktreeRefActions: Bool? = nil, workspaceSetupRun: Bool? = nil, workspaceTerminals: Bool? = nil, checkoutForgeSetAutoMerge: Bool? = nil, checkoutGithubSetAutoMerge: Bool? = nil, githubCheckDetails: Bool? = nil, forgeCheckDetails: Bool? = nil, forgeSearch: Bool? = nil, daemonStatusRpc: Bool? = nil, tailscale: Bool? = nil, daemonConfigReload: Bool? = nil, speechSettings: Bool? = nil, relayConfig: Bool? = nil, pushTokenRevocation: Bool? = nil, pushNotificationPreferences: Bool? = nil, plugins: Bool? = nil, pluginManagement: Bool? = nil, pluginLogs: Bool? = nil, pluginGitManagement: Bool? = nil, pluginSourceInstallation: Bool? = nil, pluginSourceUpdates: Bool? = nil, pluginRegistry: Bool? = nil, pluginThemes: Bool? = nil, pluginSettings: Bool? = nil, pluginTimelineItems: Bool? = nil, pluginSubscriptions: Bool? = nil, pluginNotifications: Bool? = nil, skillManagement: Bool? = nil, idleRuntimeCleanupSetting: Bool? = nil, resumeOnStartupSetting: Bool? = nil, metadataGenerationInstructions: Bool? = nil, terminalRestoreModes: Bool? = nil, terminalInputModeReplay: Bool? = nil, terminalSizeOwnership: Bool? = nil, terminalGraphemeWidths: Bool? = nil, rewind: Bool? = nil, agentTimelinePromptIndex: Bool? = nil, agentHistorySearch: Bool? = nil, checkoutRefresh: Bool? = nil, workspaceMultiplicity: Bool? = nil, projectRemove: Bool? = nil, projectAdd: Bool? = nil, worktreeRestore: Bool? = nil, workspaceRecovery: Bool? = nil, workspaceArchiveUndo: Bool? = nil, workspaceFileEditing: Bool? = nil, fileByteWrites: Bool? = nil, providerUsageList: Bool? = nil, agentDetach: Bool? = nil, agentThinkingUpdate: Bool? = nil, daemonDiagnostics: Bool? = nil, daemonSelfUpdate: Bool? = nil, terminalsSurviveRestart: Bool? = nil, agentForkContext: Bool? = nil, agentForkContextCursor: Bool? = nil, providerSubagents: Bool? = nil, agentBackgroundWork: Bool? = nil, agentBackgroundWorkStop: Bool? = nil, projectedSubagentTimeline: Bool? = nil, wholeTurnTimeline: Bool? = nil, providerSubagentNesting: Bool? = nil, workspacePinning: Bool? = nil, workspaceMarkUnread: Bool? = nil, hubRelationship: Bool? = nil, relayProtectedSecurity: Bool? = nil, projectGithubClone: Bool? = nil, workspaceGithubRepositorySearch: Bool? = nil, projectCreateDirectory: Bool? = nil, projectList: Bool? = nil, projectSuggestions: Bool? = nil, commitsList: Bool? = nil, commitBaseClassification: Bool? = nil, providerRemoval: Bool? = nil, hopliteProvider: Bool? = nil, fxProvider: Bool? = nil, gooseProvider: Bool? = nil, hermesProvider: Bool? = nil, importSessionWorkspaceTarget: Bool? = nil, importSessionSearch: Bool? = nil, forgeProviders: Bool? = nil, selectiveAgentTimeline: Bool? = nil, timelineFreshnessCheck: Bool? = nil, explicitEventSubscriptions: Bool? = nil, ownedSubscriptions: Bool? = nil, providerOptionControls: Bool? = nil, entityMetadata: Bool? = nil, diffSubscription: Bool? = nil, binaryChunkingV1: Bool? = nil, workspaceSetupObservation: Bool? = nil, workspaceSortTimes: Bool? = nil, canonicalSubmittedPrompts: Bool? = nil, agentMessageProvenance: Bool? = nil, agentMessageBatching: Bool? = nil, agentActiveTurnBehaviors: Bool? = nil, agentTurnIdentity: Bool? = nil, stableProjectIdentity: Bool? = nil, workspaceScriptManagement: Bool? = nil, projectCustomIcon: Bool? = nil, fsEntryOps: Bool? = nil, fsEntryDuplicate: Bool? = nil, checkoutDiscardChanges: Bool? = nil, checkoutDiffAll: Bool? = nil, agentProfiles: Bool? = nil, agentConfigApply: Bool? = nil, networkTunnel: Bool? = nil) {
        self.agentRequestReceipts = agentRequestReceipts
        self.workspaceRequestReceipts = workspaceRequestReceipts
        self.creationLifecycle = creationLifecycle
        self.hubAgentRpc = hubAgentRpc
        self.internalAgents = internalAgents
        self.internalWorkspaces = internalWorkspaces
        self.backgroundWorkspaces = backgroundWorkspaces
        self.backgroundAgents = backgroundAgents
        self.providersSnapshot = providersSnapshot
        self.connectedHosts = connectedHosts
        self.hostMultiplexing = hostMultiplexing
        self.usageSetting = usageSetting
        self.usageSources = usageSources
        self.providerInstallation = providerInstallation
        self.providersSnapshotCwd = providersSnapshotCwd
        self.directorySync = directorySync
        self.workspaceLabels = workspaceLabels
        self.terminalCollection = terminalCollection
        self.workspaceBaseBranch = workspaceBaseBranch
        self.checkoutWorktreeList = checkoutWorktreeList
        self.worktreeRefActions = worktreeRefActions
        self.workspaceSetupRun = workspaceSetupRun
        self.workspaceTerminals = workspaceTerminals
        self.checkoutForgeSetAutoMerge = checkoutForgeSetAutoMerge
        self.checkoutGithubSetAutoMerge = checkoutGithubSetAutoMerge
        self.githubCheckDetails = githubCheckDetails
        self.forgeCheckDetails = forgeCheckDetails
        self.forgeSearch = forgeSearch
        self.daemonStatusRpc = daemonStatusRpc
        self.tailscale = tailscale
        self.daemonConfigReload = daemonConfigReload
        self.speechSettings = speechSettings
        self.relayConfig = relayConfig
        self.pushTokenRevocation = pushTokenRevocation
        self.pushNotificationPreferences = pushNotificationPreferences
        self.plugins = plugins
        self.pluginManagement = pluginManagement
        self.pluginLogs = pluginLogs
        self.pluginGitManagement = pluginGitManagement
        self.pluginSourceInstallation = pluginSourceInstallation
        self.pluginSourceUpdates = pluginSourceUpdates
        self.pluginRegistry = pluginRegistry
        self.pluginThemes = pluginThemes
        self.pluginSettings = pluginSettings
        self.pluginTimelineItems = pluginTimelineItems
        self.pluginSubscriptions = pluginSubscriptions
        self.pluginNotifications = pluginNotifications
        self.skillManagement = skillManagement
        self.idleRuntimeCleanupSetting = idleRuntimeCleanupSetting
        self.resumeOnStartupSetting = resumeOnStartupSetting
        self.metadataGenerationInstructions = metadataGenerationInstructions
        self.terminalRestoreModes = terminalRestoreModes
        self.terminalInputModeReplay = terminalInputModeReplay
        self.terminalSizeOwnership = terminalSizeOwnership
        self.terminalGraphemeWidths = terminalGraphemeWidths
        self.rewind = rewind
        self.agentTimelinePromptIndex = agentTimelinePromptIndex
        self.agentHistorySearch = agentHistorySearch
        self.checkoutRefresh = checkoutRefresh
        self.workspaceMultiplicity = workspaceMultiplicity
        self.projectRemove = projectRemove
        self.projectAdd = projectAdd
        self.worktreeRestore = worktreeRestore
        self.workspaceRecovery = workspaceRecovery
        self.workspaceArchiveUndo = workspaceArchiveUndo
        self.workspaceFileEditing = workspaceFileEditing
        self.fileByteWrites = fileByteWrites
        self.providerUsageList = providerUsageList
        self.agentDetach = agentDetach
        self.agentThinkingUpdate = agentThinkingUpdate
        self.daemonDiagnostics = daemonDiagnostics
        self.daemonSelfUpdate = daemonSelfUpdate
        self.terminalsSurviveRestart = terminalsSurviveRestart
        self.agentForkContext = agentForkContext
        self.agentForkContextCursor = agentForkContextCursor
        self.providerSubagents = providerSubagents
        self.agentBackgroundWork = agentBackgroundWork
        self.agentBackgroundWorkStop = agentBackgroundWorkStop
        self.projectedSubagentTimeline = projectedSubagentTimeline
        self.wholeTurnTimeline = wholeTurnTimeline
        self.providerSubagentNesting = providerSubagentNesting
        self.workspacePinning = workspacePinning
        self.workspaceMarkUnread = workspaceMarkUnread
        self.hubRelationship = hubRelationship
        self.relayProtectedSecurity = relayProtectedSecurity
        self.projectGithubClone = projectGithubClone
        self.workspaceGithubRepositorySearch = workspaceGithubRepositorySearch
        self.projectCreateDirectory = projectCreateDirectory
        self.projectList = projectList
        self.projectSuggestions = projectSuggestions
        self.commitsList = commitsList
        self.commitBaseClassification = commitBaseClassification
        self.providerRemoval = providerRemoval
        self.hopliteProvider = hopliteProvider
        self.fxProvider = fxProvider
        self.gooseProvider = gooseProvider
        self.hermesProvider = hermesProvider
        self.importSessionWorkspaceTarget = importSessionWorkspaceTarget
        self.importSessionSearch = importSessionSearch
        self.forgeProviders = forgeProviders
        self.selectiveAgentTimeline = selectiveAgentTimeline
        self.timelineFreshnessCheck = timelineFreshnessCheck
        self.explicitEventSubscriptions = explicitEventSubscriptions
        self.ownedSubscriptions = ownedSubscriptions
        self.providerOptionControls = providerOptionControls
        self.entityMetadata = entityMetadata
        self.diffSubscription = diffSubscription
        self.binaryChunkingV1 = binaryChunkingV1
        self.workspaceSetupObservation = workspaceSetupObservation
        self.workspaceSortTimes = workspaceSortTimes
        self.canonicalSubmittedPrompts = canonicalSubmittedPrompts
        self.agentMessageProvenance = agentMessageProvenance
        self.agentMessageBatching = agentMessageBatching
        self.agentActiveTurnBehaviors = agentActiveTurnBehaviors
        self.agentTurnIdentity = agentTurnIdentity
        self.stableProjectIdentity = stableProjectIdentity
        self.workspaceScriptManagement = workspaceScriptManagement
        self.projectCustomIcon = projectCustomIcon
        self.fsEntryOps = fsEntryOps
        self.fsEntryDuplicate = fsEntryDuplicate
        self.checkoutDiscardChanges = checkoutDiscardChanges
        self.checkoutDiffAll = checkoutDiffAll
        self.agentProfiles = agentProfiles
        self.agentConfigApply = agentConfigApply
        self.networkTunnel = networkTunnel
    }
}

public struct ServerInfoStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "server_info"
    public var protocolVersion: Int?
    public var serverId: String
    public var hostname: JSONValue?
    public var version: JSONValue?
    public var machineKind: String?
    public var sourceId: String?
    public var permissions: [String]?
    public var desktopManaged: Bool?
    public var capabilities: JSONValue?
    public var features: ServerInfoStatusPayloadFeatures?

    public init(protocolVersion: Int? = nil, serverId: String, hostname: JSONValue? = nil, version: JSONValue? = nil, machineKind: String? = nil, sourceId: String? = nil, permissions: [String]? = nil, desktopManaged: Bool? = nil, capabilities: JSONValue? = nil, features: ServerInfoStatusPayloadFeatures? = nil) {
        self.protocolVersion = protocolVersion
        self.serverId = serverId
        self.hostname = hostname
        self.version = version
        self.machineKind = machineKind
        self.sourceId = sourceId
        self.permissions = permissions
        self.desktopManaged = desktopManaged
        self.capabilities = capabilities
        self.features = features
    }
}

public struct AgentSnapshotFeatureToggle: Codable, Sendable, Equatable {
    public var type: String = "toggle"
    public var id: String
    public var label: String
    public var description: String?
    public var tooltip: String?
    public var icon: String?
    public var value: Bool

    public init(id: String, label: String, description: String? = nil, tooltip: String? = nil, icon: String? = nil, value: Bool) {
        self.id = id
        self.label = label
        self.description = description
        self.tooltip = tooltip
        self.icon = icon
        self.value = value
    }
}

public struct AgentSnapshotFeatureSelectOption: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var description: String?
    public var isDefault: Bool?
    public var metadata: [String: JSONValue]?

    public init(id: String, label: String, description: String? = nil, isDefault: Bool? = nil, metadata: [String: JSONValue]? = nil) {
        self.id = id
        self.label = label
        self.description = description
        self.isDefault = isDefault
        self.metadata = metadata
    }
}

public struct AgentSnapshotFeatureSelect: Codable, Sendable, Equatable {
    public var type: String = "select"
    public var id: String
    public var label: String
    public var description: String?
    public var tooltip: String?
    public var icon: String?
    public var desktopTrigger: String?
    public var value: String?
    public var options: [AgentSnapshotFeatureSelectOption]

    public init(id: String, label: String, description: String? = nil, tooltip: String? = nil, icon: String? = nil, desktopTrigger: String? = nil, value: String? = nil, options: [AgentSnapshotFeatureSelectOption]) {
        self.id = id
        self.label = label
        self.description = description
        self.tooltip = tooltip
        self.icon = icon
        self.desktopTrigger = desktopTrigger
        self.value = value
        self.options = options
    }
}

public enum AgentSnapshotFeature: Codable, Sendable, Equatable {
    case toggle(AgentSnapshotFeatureToggle)
    case select(AgentSnapshotFeatureSelect)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "toggle":
            if let v = try? AgentSnapshotFeatureToggle(from: decoder) { self = .toggle(v) } else { self = .unrecognized(raw) }
        case "select":
            if let v = try? AgentSnapshotFeatureSelect(from: decoder) { self = .select(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .toggle(let v): try v.encode(to: encoder)
        case .select(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentSnapshotControlToggle: Codable, Sendable, Equatable {
    public var type: String = "toggle"
    public var key: String
    public var label: String
    public var description: String?
    public var tooltip: String?
    public var icon: String?
    public var defaultValue: Bool?

    public init(key: String, label: String, description: String? = nil, tooltip: String? = nil, icon: String? = nil, defaultValue: Bool? = nil) {
        self.key = key
        self.label = label
        self.description = description
        self.tooltip = tooltip
        self.icon = icon
        self.defaultValue = defaultValue
    }
}

public struct AgentSnapshotControlSelectChoice: Codable, Sendable, Equatable {
    public var value: String
    public var label: String
    public var description: String?

    public init(value: String, label: String, description: String? = nil) {
        self.value = value
        self.label = label
        self.description = description
    }
}

public struct AgentSnapshotControlSelect: Codable, Sendable, Equatable {
    public var type: String = "select"
    public var key: String
    public var label: String
    public var description: String?
    public var tooltip: String?
    public var icon: String?
    public var desktopTrigger: String?
    public var defaultValue: String?
    public var choices: [AgentSnapshotControlSelectChoice]

    public init(key: String, label: String, description: String? = nil, tooltip: String? = nil, icon: String? = nil, desktopTrigger: String? = nil, defaultValue: String? = nil, choices: [AgentSnapshotControlSelectChoice]) {
        self.key = key
        self.label = label
        self.description = description
        self.tooltip = tooltip
        self.icon = icon
        self.desktopTrigger = desktopTrigger
        self.defaultValue = defaultValue
        self.choices = choices
    }
}

public enum AgentSnapshotControl: Codable, Sendable, Equatable {
    case toggle(AgentSnapshotControlToggle)
    case select(AgentSnapshotControlSelect)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "toggle":
            if let v = try? AgentSnapshotControlToggle(from: decoder) { self = .toggle(v) } else { self = .unrecognized(raw) }
        case "select":
            if let v = try? AgentSnapshotControlSelect(from: decoder) { self = .select(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .toggle(let v): try v.encode(to: encoder)
        case .select(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentSnapshotBackgroundWork: Codable, Sendable, Equatable {
    public var count: Int
    public var runningCount: Int?

    public init(count: Int, runningCount: Int? = nil) {
        self.count = count
        self.runningCount = runningCount
    }
}

public struct AgentSnapshotActiveTurn: Codable, Sendable, Equatable {
    public var turnId: String
    public var startedAt: String?

    public init(turnId: String, startedAt: String? = nil) {
        self.turnId = turnId
        self.startedAt = startedAt
    }
}

public struct AgentSnapshotCapabilities: Codable, Sendable, Equatable {
    public var supportsStreaming: Bool
    public var supportsSessionPersistence: Bool
    public var supportsSessionListing: Bool?
    public var supportsDynamicModes: Bool
    public var supportsMcpServers: Bool
    public var supportsReasoningStream: Bool
    public var supportsToolInvocations: Bool
    public var supportsRewindConversation: Bool?
    public var supportsRewindFiles: Bool?
    public var supportsRewindBoth: Bool?

    public init(supportsStreaming: Bool, supportsSessionPersistence: Bool, supportsSessionListing: Bool? = nil, supportsDynamicModes: Bool, supportsMcpServers: Bool, supportsReasoningStream: Bool, supportsToolInvocations: Bool, supportsRewindConversation: Bool? = nil, supportsRewindFiles: Bool? = nil, supportsRewindBoth: Bool? = nil) {
        self.supportsStreaming = supportsStreaming
        self.supportsSessionPersistence = supportsSessionPersistence
        self.supportsSessionListing = supportsSessionListing
        self.supportsDynamicModes = supportsDynamicModes
        self.supportsMcpServers = supportsMcpServers
        self.supportsReasoningStream = supportsReasoningStream
        self.supportsToolInvocations = supportsToolInvocations
        self.supportsRewindConversation = supportsRewindConversation
        self.supportsRewindFiles = supportsRewindFiles
        self.supportsRewindBoth = supportsRewindBoth
    }
}

public struct AgentSnapshotAvailableMode: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var description: String?
    public var icon: String?
    public var colorTier: String?

    public init(id: String, label: String, description: String? = nil, icon: String? = nil, colorTier: String? = nil) {
        self.id = id
        self.label = label
        self.description = description
        self.icon = icon
        self.colorTier = colorTier
    }
}

public struct ToolDetailWorktreeSetupCommand: Codable, Sendable, Equatable {
    public var index: Int
    public var command: String
    public var cwd: String
    public var log: String?
    public var status: String
    public var exitCode: Double?
    public var durationMs: Double?

    public init(index: Int, command: String, cwd: String, log: String? = nil, status: String, exitCode: Double? = nil, durationMs: Double? = nil) {
        self.index = index
        self.command = command
        self.cwd = cwd
        self.log = log
        self.status = status
        self.exitCode = exitCode
        self.durationMs = durationMs
    }
}

public struct ToolDetailWorktreeSetup: Codable, Sendable, Equatable {
    public var type: String = "worktree_setup"
    public var worktreePath: String
    public var branchName: String
    public var log: String
    public var commands: [ToolDetailWorktreeSetupCommand]
    public var truncated: Bool?

    public init(worktreePath: String, branchName: String, log: String, commands: [ToolDetailWorktreeSetupCommand], truncated: Bool? = nil) {
        self.worktreePath = worktreePath
        self.branchName = branchName
        self.log = log
        self.commands = commands
        self.truncated = truncated
    }
}

public struct ToolDetailShell: Codable, Sendable, Equatable {
    public var type: String = "shell"
    public var command: String
    public var cwd: String?
    public var output: String?
    public var exitCode: Double?

    public init(command: String, cwd: String? = nil, output: String? = nil, exitCode: Double? = nil) {
        self.command = command
        self.cwd = cwd
        self.output = output
        self.exitCode = exitCode
    }
}

public struct ToolDetailRead: Codable, Sendable, Equatable {
    public var type: String = "read"
    public var filePath: String
    public var content: String?
    public var offset: Double?
    public var limit: Double?

    public init(filePath: String, content: String? = nil, offset: Double? = nil, limit: Double? = nil) {
        self.filePath = filePath
        self.content = content
        self.offset = offset
        self.limit = limit
    }
}

public struct ToolDetailEdit: Codable, Sendable, Equatable {
    public var type: String = "edit"
    public var filePath: String
    public var oldString: String?
    public var newString: String?
    public var unifiedDiff: String?

    public init(filePath: String, oldString: String? = nil, newString: String? = nil, unifiedDiff: String? = nil) {
        self.filePath = filePath
        self.oldString = oldString
        self.newString = newString
        self.unifiedDiff = unifiedDiff
    }
}

public struct ToolDetailWrite: Codable, Sendable, Equatable {
    public var type: String = "write"
    public var filePath: String
    public var content: String?

    public init(filePath: String, content: String? = nil) {
        self.filePath = filePath
        self.content = content
    }
}

public struct ToolDetailSearchWebResult: Codable, Sendable, Equatable {
    public var title: String
    public var url: String

    public init(title: String, url: String) {
        self.title = title
        self.url = url
    }
}

public struct ToolDetailSearch: Codable, Sendable, Equatable {
    public var type: String = "search"
    public var query: String
    public var toolName: String?
    public var content: String?
    public var filePaths: [String]?
    public var webResults: [ToolDetailSearchWebResult]?
    public var annotations: [String]?
    public var numFiles: Double?
    public var numMatches: Double?
    public var durationMs: Double?
    public var durationSeconds: Double?
    public var truncated: Bool?
    public var mode: String?

    public init(query: String, toolName: String? = nil, content: String? = nil, filePaths: [String]? = nil, webResults: [ToolDetailSearchWebResult]? = nil, annotations: [String]? = nil, numFiles: Double? = nil, numMatches: Double? = nil, durationMs: Double? = nil, durationSeconds: Double? = nil, truncated: Bool? = nil, mode: String? = nil) {
        self.query = query
        self.toolName = toolName
        self.content = content
        self.filePaths = filePaths
        self.webResults = webResults
        self.annotations = annotations
        self.numFiles = numFiles
        self.numMatches = numMatches
        self.durationMs = durationMs
        self.durationSeconds = durationSeconds
        self.truncated = truncated
        self.mode = mode
    }
}

public struct ToolDetailFetch: Codable, Sendable, Equatable {
    public var type: String = "fetch"
    public var url: String
    public var prompt: String?
    public var result: String?
    public var code: Double?
    public var codeText: String?
    public var bytes: Double?
    public var durationMs: Double?

    public init(url: String, prompt: String? = nil, result: String? = nil, code: Double? = nil, codeText: String? = nil, bytes: Double? = nil, durationMs: Double? = nil) {
        self.url = url
        self.prompt = prompt
        self.result = result
        self.code = code
        self.codeText = codeText
        self.bytes = bytes
        self.durationMs = durationMs
    }
}

public struct ToolDetailSubAgentAction: Codable, Sendable, Equatable {
    public var index: Int
    public var toolName: String
    public var summary: String?

    public init(index: Int, toolName: String, summary: String? = nil) {
        self.index = index
        self.toolName = toolName
        self.summary = summary
    }
}

public struct ToolDetailSubAgent: Codable, Sendable, Equatable {
    public var type: String = "sub_agent"
    public var subAgentType: String?
    public var description: String?
    public var childSessionId: String?
    public var log: String?
    public var actions: [ToolDetailSubAgentAction]?

    public init(subAgentType: String? = nil, description: String? = nil, childSessionId: String? = nil, log: String? = nil, actions: [ToolDetailSubAgentAction]? = nil) {
        self.subAgentType = subAgentType
        self.description = description
        self.childSessionId = childSessionId
        self.log = log
        self.actions = actions
    }
}

public struct ToolDetailPlainText: Codable, Sendable, Equatable {
    public var type: String = "plain_text"
    public var label: String?
    public var text: String?
    public var icon: String?

    public init(label: String? = nil, text: String? = nil, icon: String? = nil) {
        self.label = label
        self.text = text
        self.icon = icon
    }
}

public struct ToolDetailPlan: Codable, Sendable, Equatable {
    public var type: String = "plan"
    public var text: String

    public init(text: String) {
        self.text = text
    }
}

public struct ToolDetailUnknown: Codable, Sendable, Equatable {
    public var type: String = "unknown"
    public var input: JSONValue?
    public var output: JSONValue?

    public init(input: JSONValue? = nil, output: JSONValue? = nil) {
        self.input = input
        self.output = output
    }
}

public enum ToolDetail: Codable, Sendable, Equatable {
    case worktreeSetup(ToolDetailWorktreeSetup)
    case shell(ToolDetailShell)
    case read(ToolDetailRead)
    case edit(ToolDetailEdit)
    case write(ToolDetailWrite)
    case search(ToolDetailSearch)
    case fetch(ToolDetailFetch)
    case subAgent(ToolDetailSubAgent)
    case plainText(ToolDetailPlainText)
    case plan(ToolDetailPlan)
    case unknown(ToolDetailUnknown)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "worktree_setup":
            if let v = try? ToolDetailWorktreeSetup(from: decoder) { self = .worktreeSetup(v) } else { self = .unrecognized(raw) }
        case "shell":
            if let v = try? ToolDetailShell(from: decoder) { self = .shell(v) } else { self = .unrecognized(raw) }
        case "read":
            if let v = try? ToolDetailRead(from: decoder) { self = .read(v) } else { self = .unrecognized(raw) }
        case "edit":
            if let v = try? ToolDetailEdit(from: decoder) { self = .edit(v) } else { self = .unrecognized(raw) }
        case "write":
            if let v = try? ToolDetailWrite(from: decoder) { self = .write(v) } else { self = .unrecognized(raw) }
        case "search":
            if let v = try? ToolDetailSearch(from: decoder) { self = .search(v) } else { self = .unrecognized(raw) }
        case "fetch":
            if let v = try? ToolDetailFetch(from: decoder) { self = .fetch(v) } else { self = .unrecognized(raw) }
        case "sub_agent":
            if let v = try? ToolDetailSubAgent(from: decoder) { self = .subAgent(v) } else { self = .unrecognized(raw) }
        case "plain_text":
            if let v = try? ToolDetailPlainText(from: decoder) { self = .plainText(v) } else { self = .unrecognized(raw) }
        case "plan":
            if let v = try? ToolDetailPlan(from: decoder) { self = .plan(v) } else { self = .unrecognized(raw) }
        case "unknown":
            if let v = try? ToolDetailUnknown(from: decoder) { self = .unknown(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .worktreeSetup(let v): try v.encode(to: encoder)
        case .shell(let v): try v.encode(to: encoder)
        case .read(let v): try v.encode(to: encoder)
        case .edit(let v): try v.encode(to: encoder)
        case .write(let v): try v.encode(to: encoder)
        case .search(let v): try v.encode(to: encoder)
        case .fetch(let v): try v.encode(to: encoder)
        case .subAgent(let v): try v.encode(to: encoder)
        case .plainText(let v): try v.encode(to: encoder)
        case .plan(let v): try v.encode(to: encoder)
        case .unknown(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PermissionRequestAction: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var behavior: String
    public var variant: String?
    public var intent: String?

    public init(id: String, label: String, behavior: String, variant: String? = nil, intent: String? = nil) {
        self.id = id
        self.label = label
        self.behavior = behavior
        self.variant = variant
        self.intent = intent
    }
}

public struct PermissionRequest: Codable, Sendable, Equatable {
    public var id: String
    public var provider: String
    public var name: String
    public var kind: String
    public var title: String?
    public var description: String?
    public var input: [String: JSONValue]?
    public var detail: ToolDetail?
    public var suggestions: [[String: JSONValue]]?
    public var actions: [PermissionRequestAction]?
    public var metadata: [String: JSONValue]?

    public init(id: String, provider: String, name: String, kind: String, title: String? = nil, description: String? = nil, input: [String: JSONValue]? = nil, detail: ToolDetail? = nil, suggestions: [[String: JSONValue]]? = nil, actions: [PermissionRequestAction]? = nil, metadata: [String: JSONValue]? = nil) {
        self.id = id
        self.provider = provider
        self.name = name
        self.kind = kind
        self.title = title
        self.description = description
        self.input = input
        self.detail = detail
        self.suggestions = suggestions
        self.actions = actions
        self.metadata = metadata
    }
}

public struct AgentSnapshotPersistence: Codable, Sendable, Equatable {
    public var provider: String
    public var sessionId: String
    public var nativeHandle: String?
    public var metadata: [String: JSONValue]?

    public init(provider: String, sessionId: String, nativeHandle: String? = nil, metadata: [String: JSONValue]? = nil) {
        self.provider = provider
        self.sessionId = sessionId
        self.nativeHandle = nativeHandle
        self.metadata = metadata
    }
}

public struct AgentSnapshotRuntimeInfo: Codable, Sendable, Equatable {
    public var provider: String
    public var sessionId: String?
    public var model: String?
    public var thinkingOptionId: String?
    public var modeId: String?
    public var extra: [String: JSONValue]?

    public init(provider: String, sessionId: String? = nil, model: String? = nil, thinkingOptionId: String? = nil, modeId: String? = nil, extra: [String: JSONValue]? = nil) {
        self.provider = provider
        self.sessionId = sessionId
        self.model = model
        self.thinkingOptionId = thinkingOptionId
        self.modeId = modeId
        self.extra = extra
    }
}

public struct AgentSnapshotLastUsage: Codable, Sendable, Equatable {
    public var inputTokens: Double?
    public var cachedInputTokens: Double?
    public var outputTokens: Double?
    public var totalCostUsd: Double?
    public var contextWindowMaxTokens: Double?
    public var contextWindowUsedTokens: Double?

    public init(inputTokens: Double? = nil, cachedInputTokens: Double? = nil, outputTokens: Double? = nil, totalCostUsd: Double? = nil, contextWindowMaxTokens: Double? = nil, contextWindowUsedTokens: Double? = nil) {
        self.inputTokens = inputTokens
        self.cachedInputTokens = cachedInputTokens
        self.outputTokens = outputTokens
        self.totalCostUsd = totalCostUsd
        self.contextWindowMaxTokens = contextWindowMaxTokens
        self.contextWindowUsedTokens = contextWindowUsedTokens
    }
}

public struct AgentSnapshotSessionMetric: Codable, Sendable, Equatable {
    public var label: String
    public var value: String
    public var tone: String?

    public init(label: String, value: String, tone: String? = nil) {
        self.label = label
        self.value = value
        self.tone = tone
    }
}

public struct AgentSnapshot: Codable, Sendable, Equatable {
    public var id: String
    public var provider: String
    public var cwd: String
    public var workspaceId: String?
    public var model: String?
    public var features: [AgentSnapshotFeature]?
    public var options: [String: JSONValue]?
    public var controls: [AgentSnapshotControl]?
    public var thinkingOptionId: String?
    public var effectiveThinkingOptionId: String?
    public var createdAt: String
    public var updatedAt: String
    public var lastUserMessageAt: String?
    public var status: String
    public var backgroundWork: AgentSnapshotBackgroundWork?
    public var activeTurn: AgentSnapshotActiveTurn?
    public var capabilities: AgentSnapshotCapabilities
    public var currentModeId: String?
    public var availableModes: [AgentSnapshotAvailableMode]
    public var pendingPermissions: [PermissionRequest]
    public var persistence: AgentSnapshotPersistence?
    public var runtimeInfo: AgentSnapshotRuntimeInfo?
    public var usageScopeKey: String?
    public var lastUsage: AgentSnapshotLastUsage?
    public var sessionMetrics: [AgentSnapshotSessionMetric]?
    public var lastError: String?
    public var title: String?
    public var labels: [String: String]?
    public var metadata: [String: JSONValue]?
    public var requiresAttention: Bool?
    public var attentionReason: String?
    public var attentionTimestamp: String?
    public var archivedAt: String?
    public var providerUnavailable: Bool?
    public var `internal`: Bool?
    public var background: Bool?

    public init(id: String, provider: String, cwd: String, workspaceId: String? = nil, model: String? = nil, features: [AgentSnapshotFeature]? = nil, options: [String: JSONValue]? = nil, controls: [AgentSnapshotControl]? = nil, thinkingOptionId: String? = nil, effectiveThinkingOptionId: String? = nil, createdAt: String, updatedAt: String, lastUserMessageAt: String? = nil, status: String, backgroundWork: AgentSnapshotBackgroundWork? = nil, activeTurn: AgentSnapshotActiveTurn? = nil, capabilities: AgentSnapshotCapabilities, currentModeId: String? = nil, availableModes: [AgentSnapshotAvailableMode], pendingPermissions: [PermissionRequest], persistence: AgentSnapshotPersistence? = nil, runtimeInfo: AgentSnapshotRuntimeInfo? = nil, usageScopeKey: String? = nil, lastUsage: AgentSnapshotLastUsage? = nil, sessionMetrics: [AgentSnapshotSessionMetric]? = nil, lastError: String? = nil, title: String? = nil, labels: [String: String]? = nil, metadata: [String: JSONValue]? = nil, requiresAttention: Bool? = nil, attentionReason: String? = nil, attentionTimestamp: String? = nil, archivedAt: String? = nil, providerUnavailable: Bool? = nil, `internal`: Bool? = nil, background: Bool? = nil) {
        self.id = id
        self.provider = provider
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.model = model
        self.features = features
        self.options = options
        self.controls = controls
        self.thinkingOptionId = thinkingOptionId
        self.effectiveThinkingOptionId = effectiveThinkingOptionId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUserMessageAt = lastUserMessageAt
        self.status = status
        self.backgroundWork = backgroundWork
        self.activeTurn = activeTurn
        self.capabilities = capabilities
        self.currentModeId = currentModeId
        self.availableModes = availableModes
        self.pendingPermissions = pendingPermissions
        self.persistence = persistence
        self.runtimeInfo = runtimeInfo
        self.usageScopeKey = usageScopeKey
        self.lastUsage = lastUsage
        self.sessionMetrics = sessionMetrics
        self.lastError = lastError
        self.title = title
        self.labels = labels
        self.metadata = metadata
        self.requiresAttention = requiresAttention
        self.attentionReason = attentionReason
        self.attentionTimestamp = attentionTimestamp
        self.archivedAt = archivedAt
        self.providerUnavailable = providerUnavailable
        self.`internal` = `internal`
        self.background = background
    }
}

public struct FetchAgentsRequestMessageFilter: Codable, Sendable, Equatable {
    public var labels: [String: String]?
    public var projectKeys: [String]?
    public var statuses: [String]?
    public var includeArchived: Bool?
    public var requiresAttention: Bool?
    public var thinkingOptionId: String?
    public var includeInternal: Bool?
    public var includeBackground: Bool?

    public init(labels: [String: String]? = nil, projectKeys: [String]? = nil, statuses: [String]? = nil, includeArchived: Bool? = nil, requiresAttention: Bool? = nil, thinkingOptionId: String? = nil, includeInternal: Bool? = nil, includeBackground: Bool? = nil) {
        self.labels = labels
        self.projectKeys = projectKeys
        self.statuses = statuses
        self.includeArchived = includeArchived
        self.requiresAttention = requiresAttention
        self.thinkingOptionId = thinkingOptionId
        self.includeInternal = includeInternal
        self.includeBackground = includeBackground
    }
}

public struct FetchAgentsRequestMessageSortItem: Codable, Sendable, Equatable {
    public var key: String
    public var direction: String

    public init(key: String, direction: String) {
        self.key = key
        self.direction = direction
    }
}

public struct FetchAgentsRequestMessagePage: Codable, Sendable, Equatable {
    public var limit: Int
    public var cursor: String?

    public init(limit: Int, cursor: String? = nil) {
        self.limit = limit
        self.cursor = cursor
    }
}

public struct FetchAgentsRequestMessageSubscribe: Codable, Sendable, Equatable {
    public var subscriptionId: String?

    public init(subscriptionId: String? = nil) {
        self.subscriptionId = subscriptionId
    }
}

public struct FetchAgentsRequestMessageSync: Codable, Sendable, Equatable {
    public var generation: String?
    public var afterSeq: Int?

    public init(generation: String? = nil, afterSeq: Int? = nil) {
        self.generation = generation
        self.afterSeq = afterSeq
    }
}

public struct FetchAgentsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agents_request"
    public var requestId: String
    public var scope: String?
    public var includeBackground: Bool?
    public var filter: FetchAgentsRequestMessageFilter?
    public var sort: [FetchAgentsRequestMessageSortItem]?
    public var page: FetchAgentsRequestMessagePage?
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: FetchAgentsRequestMessageSync?

    public init(requestId: String, scope: String? = nil, includeBackground: Bool? = nil, filter: FetchAgentsRequestMessageFilter? = nil, sort: [FetchAgentsRequestMessageSortItem]? = nil, page: FetchAgentsRequestMessagePage? = nil, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: FetchAgentsRequestMessageSync? = nil) {
        self.requestId = requestId
        self.scope = scope
        self.includeBackground = includeBackground
        self.filter = filter
        self.sort = sort
        self.page = page
        self.subscribe = subscribe
        self.sync = sync
    }
}

public struct AgentEntryProject: Codable, Sendable, Equatable {
    public var projectKey: String
    public var projectName: String
    public var workspaceName: String?
    public var checkout: JSONValue

    public init(projectKey: String, projectName: String, workspaceName: String? = nil, checkout: JSONValue) {
        self.projectKey = projectKey
        self.projectName = projectName
        self.workspaceName = workspaceName
        self.checkout = checkout
    }
}

public struct AgentEntrySearchMatcheRange: Codable, Sendable, Equatable {
    public var start: Int
    public var length: Int

    public init(start: Int, length: Int) {
        self.start = start
        self.length = length
    }
}

public struct AgentEntrySearchMatche: Codable, Sendable, Equatable {
    public var field: String
    public var ranges: [AgentEntrySearchMatcheRange]

    public init(field: String, ranges: [AgentEntrySearchMatcheRange]) {
        self.field = field
        self.ranges = ranges
    }
}

public struct AgentEntry: Codable, Sendable, Equatable {
    public var agent: AgentSnapshot
    public var project: AgentEntryProject
    public var searchScore: Double?
    public var searchMatches: [AgentEntrySearchMatche]?
    public var syncSeq: Int?

    public init(agent: AgentSnapshot, project: AgentEntryProject, searchScore: Double? = nil, searchMatches: [AgentEntrySearchMatche]? = nil, syncSeq: Int? = nil) {
        self.agent = agent
        self.project = project
        self.searchScore = searchScore
        self.searchMatches = searchMatches
        self.syncSeq = syncSeq
    }
}

public struct FetchAgentsResponseMessagePayloadPageInfo: Codable, Sendable, Equatable {
    public var nextCursor: String?
    public var prevCursor: String?
    public var hasMore: Bool

    public init(nextCursor: String? = nil, prevCursor: String? = nil, hasMore: Bool) {
        self.nextCursor = nextCursor
        self.prevCursor = prevCursor
        self.hasMore = hasMore
    }
}

public struct FetchAgentsResponseMessagePayloadSyncRemoval: Codable, Sendable, Equatable {
    public var id: String
    public var seq: Int

    public init(id: String, seq: Int) {
        self.id = id
        self.seq = seq
    }
}

public struct FetchAgentsResponseMessagePayloadSync: Codable, Sendable, Equatable {
    public var generation: String
    public var headSeq: Int
    public var mode: String
    public var reason: String?
    public var removals: [FetchAgentsResponseMessagePayloadSyncRemoval]

    public init(generation: String, headSeq: Int, mode: String, reason: String? = nil, removals: [FetchAgentsResponseMessagePayloadSyncRemoval]) {
        self.generation = generation
        self.headSeq = headSeq
        self.mode = mode
        self.reason = reason
        self.removals = removals
    }
}

public struct FetchAgentsResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var entries: [AgentEntry]
    public var pageInfo: FetchAgentsResponseMessagePayloadPageInfo
    public var sync: FetchAgentsResponseMessagePayloadSync?

    public init(requestId: String, subscriptionId: String? = nil, entries: [AgentEntry], pageInfo: FetchAgentsResponseMessagePayloadPageInfo, sync: FetchAgentsResponseMessagePayloadSync? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.entries = entries
        self.pageInfo = pageInfo
        self.sync = sync
    }
}

public struct FetchAgentsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agents_response"
    public var payload: FetchAgentsResponseMessagePayload

    public init(payload: FetchAgentsResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentUpdateMessagePayloadUpsert: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "upsert"
    public var agent: AgentSnapshot
    public var project: AgentEntryProject?
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, agent: AgentSnapshot, project: AgentEntryProject? = nil, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.agent = agent
        self.project = project
        self.generation = generation
        self.seq = seq
    }
}

public struct AgentUpdateMessagePayloadRemove: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "remove"
    public var agentId: String
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, agentId: String, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.generation = generation
        self.seq = seq
    }
}

public enum AgentUpdateMessagePayload: Codable, Sendable, Equatable {
    case upsert(AgentUpdateMessagePayloadUpsert)
    case remove(AgentUpdateMessagePayloadRemove)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "upsert":
            if let v = try? AgentUpdateMessagePayloadUpsert(from: decoder) { self = .upsert(v) } else { self = .unrecognized(raw) }
        case "remove":
            if let v = try? AgentUpdateMessagePayloadRemove(from: decoder) { self = .remove(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .upsert(let v): try v.encode(to: encoder)
        case .remove(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_update"
    public var payload: AgentUpdateMessagePayload

    public init(payload: AgentUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct StreamEventThreadStarted: Codable, Sendable, Equatable {
    public var type: String = "thread_started"
    public var sessionId: String
    public var provider: String

    public init(sessionId: String, provider: String) {
        self.sessionId = sessionId
        self.provider = provider
    }
}

public struct StreamEventTurnStarted: Codable, Sendable, Equatable {
    public var type: String = "turn_started"
    public var provider: String
    public var turnId: String?

    public init(provider: String, turnId: String? = nil) {
        self.provider = provider
        self.turnId = turnId
    }
}

public struct StreamEventTurnCompleted: Codable, Sendable, Equatable {
    public var type: String = "turn_completed"
    public var provider: String
    public var turnId: String?
    public var usage: AgentSnapshotLastUsage?
    public var metrics: [AgentSnapshotSessionMetric]?

    public init(provider: String, turnId: String? = nil, usage: AgentSnapshotLastUsage? = nil, metrics: [AgentSnapshotSessionMetric]? = nil) {
        self.provider = provider
        self.turnId = turnId
        self.usage = usage
        self.metrics = metrics
    }
}

public struct StreamEventTurnFailed: Codable, Sendable, Equatable {
    public var type: String = "turn_failed"
    public var provider: String
    public var turnId: String?
    public var error: String
    public var code: String?
    public var diagnostic: String?

    public init(provider: String, turnId: String? = nil, error: String, code: String? = nil, diagnostic: String? = nil) {
        self.provider = provider
        self.turnId = turnId
        self.error = error
        self.code = code
        self.diagnostic = diagnostic
    }
}

public struct StreamEventTurnCanceled: Codable, Sendable, Equatable {
    public var type: String = "turn_canceled"
    public var provider: String
    public var turnId: String?
    public var reason: String

    public init(provider: String, turnId: String? = nil, reason: String) {
        self.provider = provider
        self.turnId = turnId
        self.reason = reason
    }
}

public struct TimelineItemUserMessage: Codable, Sendable, Equatable {
    public var type: String = "user_message"
    public var text: String
    public var messageId: String?
    public var clientMessageId: String?

    public init(text: String, messageId: String? = nil, clientMessageId: String? = nil) {
        self.text = text
        self.messageId = messageId
        self.clientMessageId = clientMessageId
    }
}

public struct TimelineItemAssistantMessage: Codable, Sendable, Equatable {
    public var type: String = "assistant_message"
    public var text: String
    public var messageId: String?

    public init(text: String, messageId: String? = nil) {
        self.text = text
        self.messageId = messageId
    }
}

public struct TimelineItemReasoning: Codable, Sendable, Equatable {
    public var type: String = "reasoning"
    public var text: String

    public init(text: String) {
        self.text = text
    }
}

public struct ToolCallRunningAgentMessageSender: Codable, Sendable, Equatable {
    public var id: String
    public var serverId: String?
    public var title: String?

    public init(id: String, serverId: String? = nil, title: String? = nil) {
        self.id = id
        self.serverId = serverId
        self.title = title
    }
}

public struct ToolCallRunningAgentMessage: Codable, Sendable, Equatable {
    public var event: String
    public var sender: ToolCallRunningAgentMessageSender
    public var text: String

    public init(event: String, sender: ToolCallRunningAgentMessageSender, text: String) {
        self.event = event
        self.sender = sender
        self.text = text
    }
}

public struct ToolCallRunning: Codable, Sendable, Equatable {
    public var agentMessage: ToolCallRunningAgentMessage?
    public var type: String = "tool_call"
    public var callId: String
    public var name: String
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "running"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.detail = detail
        self.metadata = metadata
        self.error = error
    }
}

public struct ToolCallCompleted: Codable, Sendable, Equatable {
    public var agentMessage: ToolCallRunningAgentMessage?
    public var type: String = "tool_call"
    public var callId: String
    public var name: String
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "completed"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.detail = detail
        self.metadata = metadata
        self.error = error
    }
}

public struct ToolCallFailed: Codable, Sendable, Equatable {
    public var agentMessage: ToolCallRunningAgentMessage?
    public var type: String = "tool_call"
    public var callId: String
    public var name: String
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "failed"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.detail = detail
        self.metadata = metadata
        self.error = error
    }
}

public struct ToolCallCanceled: Codable, Sendable, Equatable {
    public var agentMessage: ToolCallRunningAgentMessage?
    public var type: String = "tool_call"
    public var callId: String
    public var name: String
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "canceled"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.detail = detail
        self.metadata = metadata
        self.error = error
    }
}

public enum ToolCall: Codable, Sendable, Equatable {
    case running(ToolCallRunning)
    case completed(ToolCallCompleted)
    case failed(ToolCallFailed)
    case canceled(ToolCallCanceled)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "running":
            if let v = try? ToolCallRunning(from: decoder) { self = .running(v) } else { self = .unrecognized(raw) }
        case "completed":
            if let v = try? ToolCallCompleted(from: decoder) { self = .completed(v) } else { self = .unrecognized(raw) }
        case "failed":
            if let v = try? ToolCallFailed(from: decoder) { self = .failed(v) } else { self = .unrecognized(raw) }
        case "canceled":
            if let v = try? ToolCallCanceled(from: decoder) { self = .canceled(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .running(let v): try v.encode(to: encoder)
        case .completed(let v): try v.encode(to: encoder)
        case .failed(let v): try v.encode(to: encoder)
        case .canceled(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct TimelineItemTodoItem: Codable, Sendable, Equatable {
    public var text: String
    public var completed: Bool
    public var id: String?
    public var status: String?
    public var activeForm: String?

    public init(text: String, completed: Bool, id: String? = nil, status: String? = nil, activeForm: String? = nil) {
        self.text = text
        self.completed = completed
        self.id = id
        self.status = status
        self.activeForm = activeForm
    }
}

public struct TimelineItemTodo: Codable, Sendable, Equatable {
    public var type: String = "todo"
    public var items: [TimelineItemTodoItem]

    public init(items: [TimelineItemTodoItem]) {
        self.items = items
    }
}

public struct TimelineItemError: Codable, Sendable, Equatable {
    public var type: String = "error"
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public struct TimelineItemNotification: Codable, Sendable, Equatable {
    public var type: String = "notification"
    public var level: String
    public var message: String

    public init(level: String, message: String) {
        self.level = level
        self.message = message
    }
}

public struct TimelineItemCompaction: Codable, Sendable, Equatable {
    public var type: String = "compaction"
    public var status: String
    public var trigger: String?
    public var preTokens: Double?

    public init(status: String, trigger: String? = nil, preTokens: Double? = nil) {
        self.status = status
        self.trigger = trigger
        self.preTokens = preTokens
    }
}

public struct TimelineItemPlugin: Codable, Sendable, Equatable {
    public var type: String = "plugin"
    public var id: String
    public var pluginId: String
    public var kind: String
    public var version: Double
    public var data: JSONValue

    public init(id: String, pluginId: String, kind: String, version: Double, data: JSONValue) {
        self.id = id
        self.pluginId = pluginId
        self.kind = kind
        self.version = version
        self.data = data
    }
}

public enum TimelineItem: Codable, Sendable, Equatable {
    case userMessage(TimelineItemUserMessage)
    case assistantMessage(TimelineItemAssistantMessage)
    case reasoning(TimelineItemReasoning)
    case toolCall(ToolCall)
    case todo(TimelineItemTodo)
    case error(TimelineItemError)
    case notification(TimelineItemNotification)
    case compaction(TimelineItemCompaction)
    case plugin(TimelineItemPlugin)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "user_message":
            if let v = try? TimelineItemUserMessage(from: decoder) { self = .userMessage(v) } else { self = .unrecognized(raw) }
        case "assistant_message":
            if let v = try? TimelineItemAssistantMessage(from: decoder) { self = .assistantMessage(v) } else { self = .unrecognized(raw) }
        case "reasoning":
            if let v = try? TimelineItemReasoning(from: decoder) { self = .reasoning(v) } else { self = .unrecognized(raw) }
        case "tool_call":
            if let v = try? ToolCall(from: decoder) { self = .toolCall(v) } else { self = .unrecognized(raw) }
        case "todo":
            if let v = try? TimelineItemTodo(from: decoder) { self = .todo(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? TimelineItemError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        case "notification":
            if let v = try? TimelineItemNotification(from: decoder) { self = .notification(v) } else { self = .unrecognized(raw) }
        case "compaction":
            if let v = try? TimelineItemCompaction(from: decoder) { self = .compaction(v) } else { self = .unrecognized(raw) }
        case "plugin":
            if let v = try? TimelineItemPlugin(from: decoder) { self = .plugin(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .userMessage(let v): try v.encode(to: encoder)
        case .assistantMessage(let v): try v.encode(to: encoder)
        case .reasoning(let v): try v.encode(to: encoder)
        case .toolCall(let v): try v.encode(to: encoder)
        case .todo(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .notification(let v): try v.encode(to: encoder)
        case .compaction(let v): try v.encode(to: encoder)
        case .plugin(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct StreamEventTimeline: Codable, Sendable, Equatable {
    public var type: String = "timeline"
    public var provider: String
    public var item: TimelineItem
    public var turnId: String?

    public init(provider: String, item: TimelineItem, turnId: String? = nil) {
        self.provider = provider
        self.item = item
        self.turnId = turnId
    }
}

public struct StreamEventPermissionRequested: Codable, Sendable, Equatable {
    public var type: String = "permission_requested"
    public var provider: String
    public var request: PermissionRequest

    public init(provider: String, request: PermissionRequest) {
        self.provider = provider
        self.request = request
    }
}

public struct PermissionResolutionAllow: Codable, Sendable, Equatable {
    public var behavior: String = "allow"
    public var selectedActionId: String?
    public var updatedInput: [String: JSONValue]?
    public var updatedPermissions: [[String: JSONValue]]?

    public init(selectedActionId: String? = nil, updatedInput: [String: JSONValue]? = nil, updatedPermissions: [[String: JSONValue]]? = nil) {
        self.selectedActionId = selectedActionId
        self.updatedInput = updatedInput
        self.updatedPermissions = updatedPermissions
    }
}

public struct PermissionResolutionDeny: Codable, Sendable, Equatable {
    public var behavior: String = "deny"
    public var selectedActionId: String?
    public var message: String?
    public var interrupt: Bool?

    public init(selectedActionId: String? = nil, message: String? = nil, interrupt: Bool? = nil) {
        self.selectedActionId = selectedActionId
        self.message = message
        self.interrupt = interrupt
    }
}

public enum PermissionResolution: Codable, Sendable, Equatable {
    case allow(PermissionResolutionAllow)
    case deny(PermissionResolutionDeny)
    case unrecognized(JSONValue)

    public static let discriminator = "behavior"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["behavior"]?.stringValue {
        case "allow":
            if let v = try? PermissionResolutionAllow(from: decoder) { self = .allow(v) } else { self = .unrecognized(raw) }
        case "deny":
            if let v = try? PermissionResolutionDeny(from: decoder) { self = .deny(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .allow(let v): try v.encode(to: encoder)
        case .deny(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct StreamEventPermissionResolved: Codable, Sendable, Equatable {
    public var type: String = "permission_resolved"
    public var provider: String
    public var requestId: String
    public var resolution: PermissionResolution

    public init(provider: String, requestId: String, resolution: PermissionResolution) {
        self.provider = provider
        self.requestId = requestId
        self.resolution = resolution
    }
}

public struct StreamEventAttentionRequiredNotificationData: Codable, Sendable, Equatable {
    public var serverId: String
    public var workspaceId: String?
    public var agentId: String
    public var reason: String

    public init(serverId: String, workspaceId: String? = nil, agentId: String, reason: String) {
        self.serverId = serverId
        self.workspaceId = workspaceId
        self.agentId = agentId
        self.reason = reason
    }
}

public struct StreamEventAttentionRequiredNotification: Codable, Sendable, Equatable {
    public var title: String
    public var body: String
    public var data: StreamEventAttentionRequiredNotificationData

    public init(title: String, body: String, data: StreamEventAttentionRequiredNotificationData) {
        self.title = title
        self.body = body
        self.data = data
    }
}

public struct StreamEventAttentionRequired: Codable, Sendable, Equatable {
    public var type: String = "attention_required"
    public var provider: String
    public var reason: String
    public var timestamp: String
    public var shouldNotify: Bool
    public var notification: StreamEventAttentionRequiredNotification?

    public init(provider: String, reason: String, timestamp: String, shouldNotify: Bool, notification: StreamEventAttentionRequiredNotification? = nil) {
        self.provider = provider
        self.reason = reason
        self.timestamp = timestamp
        self.shouldNotify = shouldNotify
        self.notification = notification
    }
}

public enum StreamEvent: Codable, Sendable, Equatable {
    case threadStarted(StreamEventThreadStarted)
    case turnStarted(StreamEventTurnStarted)
    case turnCompleted(StreamEventTurnCompleted)
    case turnFailed(StreamEventTurnFailed)
    case turnCanceled(StreamEventTurnCanceled)
    case timeline(StreamEventTimeline)
    case permissionRequested(StreamEventPermissionRequested)
    case permissionResolved(StreamEventPermissionResolved)
    case attentionRequired(StreamEventAttentionRequired)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "thread_started":
            if let v = try? StreamEventThreadStarted(from: decoder) { self = .threadStarted(v) } else { self = .unrecognized(raw) }
        case "turn_started":
            if let v = try? StreamEventTurnStarted(from: decoder) { self = .turnStarted(v) } else { self = .unrecognized(raw) }
        case "turn_completed":
            if let v = try? StreamEventTurnCompleted(from: decoder) { self = .turnCompleted(v) } else { self = .unrecognized(raw) }
        case "turn_failed":
            if let v = try? StreamEventTurnFailed(from: decoder) { self = .turnFailed(v) } else { self = .unrecognized(raw) }
        case "turn_canceled":
            if let v = try? StreamEventTurnCanceled(from: decoder) { self = .turnCanceled(v) } else { self = .unrecognized(raw) }
        case "timeline":
            if let v = try? StreamEventTimeline(from: decoder) { self = .timeline(v) } else { self = .unrecognized(raw) }
        case "permission_requested":
            if let v = try? StreamEventPermissionRequested(from: decoder) { self = .permissionRequested(v) } else { self = .unrecognized(raw) }
        case "permission_resolved":
            if let v = try? StreamEventPermissionResolved(from: decoder) { self = .permissionResolved(v) } else { self = .unrecognized(raw) }
        case "attention_required":
            if let v = try? StreamEventAttentionRequired(from: decoder) { self = .attentionRequired(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .threadStarted(let v): try v.encode(to: encoder)
        case .turnStarted(let v): try v.encode(to: encoder)
        case .turnCompleted(let v): try v.encode(to: encoder)
        case .turnFailed(let v): try v.encode(to: encoder)
        case .turnCanceled(let v): try v.encode(to: encoder)
        case .timeline(let v): try v.encode(to: encoder)
        case .permissionRequested(let v): try v.encode(to: encoder)
        case .permissionResolved(let v): try v.encode(to: encoder)
        case .attentionRequired(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentStreamMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var event: StreamEvent
    public var timestamp: String
    public var seq: Int?
    public var epoch: String?

    public init(subscriptionId: String? = nil, agentId: String, event: StreamEvent, timestamp: String, seq: Int? = nil, epoch: String? = nil) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.event = event
        self.timestamp = timestamp
        self.seq = seq
        self.epoch = epoch
    }
}

public struct AgentStreamMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_stream"
    public var payload: AgentStreamMessagePayload

    public init(payload: AgentStreamMessagePayload) {
        self.payload = payload
    }
}

public struct AgentCreatedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "agent_created"
    public var agent: AgentSnapshot
    public var agentId: String
    public var requestId: String

    public init(agent: AgentSnapshot, agentId: String, requestId: String) {
        self.agent = agent
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentCreateFailedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "agent_create_failed"
    public var requestId: String
    public var error: String
    public var errorCode: String?

    public init(requestId: String, error: String, errorCode: String? = nil) {
        self.requestId = requestId
        self.error = error
        self.errorCode = errorCode
    }
}

public struct FetchAgentTimelineRequestMessageCursor: Codable, Sendable, Equatable {
    public var epoch: String
    public var seq: Int

    public init(epoch: String, seq: Int) {
        self.epoch = epoch
        self.seq = seq
    }
}

public struct FetchAgentTimelineRequestMessage: Codable, Sendable, Equatable {
    public var wholeTurns: Bool?
    public var type: String = "fetch_agent_timeline_request"
    public var agentId: String
    public var requestId: String
    public var direction: String?
    public var cursor: FetchAgentTimelineRequestMessageCursor?
    public var limit: Int?
    public var projection: String?
    public var mergeWindow: Bool?

    public init(wholeTurns: Bool? = nil, agentId: String, requestId: String, direction: String? = nil, cursor: FetchAgentTimelineRequestMessageCursor? = nil, limit: Int? = nil, projection: String? = nil, mergeWindow: Bool? = nil) {
        self.wholeTurns = wholeTurns
        self.agentId = agentId
        self.requestId = requestId
        self.direction = direction
        self.cursor = cursor
        self.limit = limit
        self.projection = projection
        self.mergeWindow = mergeWindow
    }
}

public struct FetchAgentTimelineResponseMessagePayloadWindow: Codable, Sendable, Equatable {
    public var minSeq: Int
    public var maxSeq: Int
    public var nextSeq: Int

    public init(minSeq: Int, maxSeq: Int, nextSeq: Int) {
        self.minSeq = minSeq
        self.maxSeq = maxSeq
        self.nextSeq = nextSeq
    }
}

public struct TimelineEntrySourceSeqRange: Codable, Sendable, Equatable {
    public var startSeq: Int
    public var endSeq: Int

    public init(startSeq: Int, endSeq: Int) {
        self.startSeq = startSeq
        self.endSeq = endSeq
    }
}

public struct TimelineEntry: Codable, Sendable, Equatable {
    public var provider: String
    public var item: TimelineItem
    public var turnId: String?
    public var timestamp: String
    public var seqStart: Int
    public var seqEnd: Int
    public var sourceSeqRanges: [TimelineEntrySourceSeqRange]
    public var collapsed: [String]
    public var turnMetrics: [AgentSnapshotSessionMetric]?

    public init(provider: String, item: TimelineItem, turnId: String? = nil, timestamp: String, seqStart: Int, seqEnd: Int, sourceSeqRanges: [TimelineEntrySourceSeqRange], collapsed: [String], turnMetrics: [AgentSnapshotSessionMetric]? = nil) {
        self.provider = provider
        self.item = item
        self.turnId = turnId
        self.timestamp = timestamp
        self.seqStart = seqStart
        self.seqEnd = seqEnd
        self.sourceSeqRanges = sourceSeqRanges
        self.collapsed = collapsed
        self.turnMetrics = turnMetrics
    }
}

public struct FetchAgentTimelineResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var agent: AgentSnapshot?
    public var direction: String
    public var projection: String
    public var epoch: String
    public var reset: Bool
    public var staleCursor: Bool
    public var gap: Bool
    public var window: FetchAgentTimelineResponseMessagePayloadWindow
    public var startCursor: FetchAgentTimelineRequestMessageCursor?
    public var endCursor: FetchAgentTimelineRequestMessageCursor?
    public var hasOlder: Bool
    public var hasNewer: Bool
    public var mergeWindow: Bool?
    public var entries: [TimelineEntry]
    public var error: String?

    public init(requestId: String, agentId: String, agent: AgentSnapshot? = nil, direction: String, projection: String, epoch: String, reset: Bool, staleCursor: Bool, gap: Bool, window: FetchAgentTimelineResponseMessagePayloadWindow, startCursor: FetchAgentTimelineRequestMessageCursor? = nil, endCursor: FetchAgentTimelineRequestMessageCursor? = nil, hasOlder: Bool, hasNewer: Bool, mergeWindow: Bool? = nil, entries: [TimelineEntry], error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.agent = agent
        self.direction = direction
        self.projection = projection
        self.epoch = epoch
        self.reset = reset
        self.staleCursor = staleCursor
        self.gap = gap
        self.window = window
        self.startCursor = startCursor
        self.endCursor = endCursor
        self.hasOlder = hasOlder
        self.hasNewer = hasNewer
        self.mergeWindow = mergeWindow
        self.entries = entries
        self.error = error
    }
}

public struct FetchAgentTimelineResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agent_timeline_response"
    public var payload: FetchAgentTimelineResponseMessagePayload

    public init(payload: FetchAgentTimelineResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetAgentTimelineSubscriptionRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.set_subscription.request"
    public var agentIds: [String]
    public var requestId: String
    public var cursors: [String: FetchAgentTimelineRequestMessageCursor]?

    public init(agentIds: [String], requestId: String, cursors: [String: FetchAgentTimelineRequestMessageCursor]? = nil) {
        self.agentIds = agentIds
        self.requestId = requestId
        self.cursors = cursors
    }
}

public struct SessionEventsSetSubscriptionRequest: Codable, Sendable, Equatable {
    public var type: String = "session.events.set_subscription.request"
    public var requestId: String
    public var events: [String]
    public var notifications: Bool?

    public init(requestId: String, events: [String], notifications: Bool? = nil) {
        self.requestId = requestId
        self.events = events
        self.notifications = notifications
    }
}

public struct CreateAgentRequestMessageConfigToolPolicyPreapprovedItem: Codable, Sendable, Equatable {
    public var kind: String = "mcp"
    public var server: String
    public var tool: String

    public init(server: String, tool: String) {
        self.server = server
        self.tool = tool
    }
}

public struct CreateAgentRequestMessageConfigToolPolicy: Codable, Sendable, Equatable {
    public var preapproved: [CreateAgentRequestMessageConfigToolPolicyPreapprovedItem]

    public init(preapproved: [CreateAgentRequestMessageConfigToolPolicyPreapprovedItem]) {
        self.preapproved = preapproved
    }
}

public struct CreateAgentRequestMessageConfigMcpServersValueStdio: Codable, Sendable, Equatable {
    public var type: String = "stdio"
    public var command: String
    public var args: [String]?
    public var env: [String: String]?
    public var alwaysLoad: Bool?

    public init(command: String, args: [String]? = nil, env: [String: String]? = nil, alwaysLoad: Bool? = nil) {
        self.command = command
        self.args = args
        self.env = env
        self.alwaysLoad = alwaysLoad
    }
}

public struct CreateAgentRequestMessageConfigMcpServersValueHttp: Codable, Sendable, Equatable {
    public var type: String = "http"
    public var url: String
    public var headers: [String: String]?
    public var alwaysLoad: Bool?

    public init(url: String, headers: [String: String]? = nil, alwaysLoad: Bool? = nil) {
        self.url = url
        self.headers = headers
        self.alwaysLoad = alwaysLoad
    }
}

public struct CreateAgentRequestMessageConfigMcpServersValueSse: Codable, Sendable, Equatable {
    public var type: String = "sse"
    public var url: String
    public var headers: [String: String]?
    public var alwaysLoad: Bool?

    public init(url: String, headers: [String: String]? = nil, alwaysLoad: Bool? = nil) {
        self.url = url
        self.headers = headers
        self.alwaysLoad = alwaysLoad
    }
}

public enum CreateAgentRequestMessageConfigMcpServersValue: Codable, Sendable, Equatable {
    case stdio(CreateAgentRequestMessageConfigMcpServersValueStdio)
    case http(CreateAgentRequestMessageConfigMcpServersValueHttp)
    case sse(CreateAgentRequestMessageConfigMcpServersValueSse)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "stdio":
            if let v = try? CreateAgentRequestMessageConfigMcpServersValueStdio(from: decoder) { self = .stdio(v) } else { self = .unrecognized(raw) }
        case "http":
            if let v = try? CreateAgentRequestMessageConfigMcpServersValueHttp(from: decoder) { self = .http(v) } else { self = .unrecognized(raw) }
        case "sse":
            if let v = try? CreateAgentRequestMessageConfigMcpServersValueSse(from: decoder) { self = .sse(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .stdio(let v): try v.encode(to: encoder)
        case .http(let v): try v.encode(to: encoder)
        case .sse(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct CreateAgentRequestMessageConfig: Codable, Sendable, Equatable {
    public var provider: String
    public var cwd: String
    public var modeId: String?
    public var model: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var title: String?
    public var providerOptions: [String: JSONValue]?
    public var toolPolicy: CreateAgentRequestMessageConfigToolPolicy?
    public var systemPrompt: String?
    public var mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]?

    public init(provider: String, cwd: String, modeId: String? = nil, model: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, title: String? = nil, providerOptions: [String: JSONValue]? = nil, toolPolicy: CreateAgentRequestMessageConfigToolPolicy? = nil, systemPrompt: String? = nil, mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]? = nil) {
        self.provider = provider
        self.cwd = cwd
        self.modeId = modeId
        self.model = model
        self.thinkingOptionId = thinkingOptionId
        self.featureValues = featureValues
        self.title = title
        self.providerOptions = providerOptions
        self.toolPolicy = toolPolicy
        self.systemPrompt = systemPrompt
        self.mcpServers = mcpServers
    }
}

public struct CreateAgentRequestMessageImage: Codable, Sendable, Equatable {
    public var data: String
    public var mimeType: String

    public init(data: String, mimeType: String) {
        self.data = data
        self.mimeType = mimeType
    }
}

public struct CreateAgentRequestMessageGitCheckoutSource: Codable, Sendable, Equatable {
    public var kind: String = "change_request"
    public var forge: String?
    public var number: Int
    public var projectPath: String?

    public init(forge: String? = nil, number: Int, projectPath: String? = nil) {
        self.forge = forge
        self.number = number
        self.projectPath = projectPath
    }
}

public struct CreateAgentRequestMessageGit: Codable, Sendable, Equatable {
    public var baseBranch: String?
    public var createNewBranch: Bool?
    public var newBranchName: String?
    public var createWorktree: Bool?
    public var worktreeSlug: String?
    public var refName: String?
    public var action: String?
    public var checkoutSource: CreateAgentRequestMessageGitCheckoutSource?
    public var githubPrNumber: Int?

    public init(baseBranch: String? = nil, createNewBranch: Bool? = nil, newBranchName: String? = nil, createWorktree: Bool? = nil, worktreeSlug: String? = nil, refName: String? = nil, action: String? = nil, checkoutSource: CreateAgentRequestMessageGitCheckoutSource? = nil, githubPrNumber: Int? = nil) {
        self.baseBranch = baseBranch
        self.createNewBranch = createNewBranch
        self.newBranchName = newBranchName
        self.createWorktree = createWorktree
        self.worktreeSlug = worktreeSlug
        self.refName = refName
        self.action = action
        self.checkoutSource = checkoutSource
        self.githubPrNumber = githubPrNumber
    }
}

public struct CreateAgentRequestMessageWorktreeBranchOff: Codable, Sendable, Equatable {
    public var mode: String = "branch-off"
    public var newBranch: String
    public var base: String?

    public init(newBranch: String, base: String? = nil) {
        self.newBranch = newBranch
        self.base = base
    }
}

public struct CreateAgentRequestMessageWorktreeCheckoutBranch: Codable, Sendable, Equatable {
    public var mode: String = "checkout-branch"
    public var branch: String

    public init(branch: String) {
        self.branch = branch
    }
}

public struct CreateAgentRequestMessageWorktreeCheckoutPr: Codable, Sendable, Equatable {
    public var mode: String = "checkout-pr"
    public var prNumber: Int

    public init(prNumber: Int) {
        self.prNumber = prNumber
    }
}

public enum CreateAgentRequestMessageWorktree: Codable, Sendable, Equatable {
    case branchOff(CreateAgentRequestMessageWorktreeBranchOff)
    case checkoutBranch(CreateAgentRequestMessageWorktreeCheckoutBranch)
    case checkoutPr(CreateAgentRequestMessageWorktreeCheckoutPr)
    case unrecognized(JSONValue)

    public static let discriminator = "mode"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["mode"]?.stringValue {
        case "branch-off":
            if let v = try? CreateAgentRequestMessageWorktreeBranchOff(from: decoder) { self = .branchOff(v) } else { self = .unrecognized(raw) }
        case "checkout-branch":
            if let v = try? CreateAgentRequestMessageWorktreeCheckoutBranch(from: decoder) { self = .checkoutBranch(v) } else { self = .unrecognized(raw) }
        case "checkout-pr":
            if let v = try? CreateAgentRequestMessageWorktreeCheckoutPr(from: decoder) { self = .checkoutPr(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .branchOff(let v): try v.encode(to: encoder)
        case .checkoutBranch(let v): try v.encode(to: encoder)
        case .checkoutPr(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct CreateAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "create_agent_request"
    public var idempotencyKey: String?
    public var config: CreateAgentRequestMessageConfig
    public var env: [String: String]?
    public var workspaceId: String?
    public var callerAgentId: String?
    public var worktreeName: String?
    public var initialPrompt: String?
    public var clientMessageId: String?
    public var outputSchema: [String: JSONValue]?
    public var images: [CreateAgentRequestMessageImage]?
    public var attachments: JSONValue?
    public var git: CreateAgentRequestMessageGit?
    public var worktree: CreateAgentRequestMessageWorktree?
    public var autoArchive: Bool?
    public var `internal`: Bool?
    public var background: Bool?
    public var labels: [String: String]?
    public var metadata: [String: JSONValue]?
    public var requestId: String

    public init(idempotencyKey: String? = nil, config: CreateAgentRequestMessageConfig, env: [String: String]? = nil, workspaceId: String? = nil, callerAgentId: String? = nil, worktreeName: String? = nil, initialPrompt: String? = nil, clientMessageId: String? = nil, outputSchema: [String: JSONValue]? = nil, images: [CreateAgentRequestMessageImage]? = nil, attachments: JSONValue? = nil, git: CreateAgentRequestMessageGit? = nil, worktree: CreateAgentRequestMessageWorktree? = nil, autoArchive: Bool? = nil, `internal`: Bool? = nil, background: Bool? = nil, labels: [String: String]? = nil, metadata: [String: JSONValue]? = nil, requestId: String) {
        self.idempotencyKey = idempotencyKey
        self.config = config
        self.env = env
        self.workspaceId = workspaceId
        self.callerAgentId = callerAgentId
        self.worktreeName = worktreeName
        self.initialPrompt = initialPrompt
        self.clientMessageId = clientMessageId
        self.outputSchema = outputSchema
        self.images = images
        self.attachments = attachments
        self.git = git
        self.worktree = worktree
        self.autoArchive = autoArchive
        self.`internal` = `internal`
        self.background = background
        self.labels = labels
        self.metadata = metadata
        self.requestId = requestId
    }
}

public struct SendAgentMessageRequest: Codable, Sendable, Equatable {
    public var type: String = "send_agent_message_request"
    public var requestId: String
    public var agentId: String
    public var text: String
    public var sourceAgentId: String?
    public var sourceAgentServerId: String?
    public var sessionMode: String?
    public var messageId: String?
    public var activeTurnBehavior: String?
    public var images: [CreateAgentRequestMessageImage]?
    public var attachments: JSONValue?

    public init(requestId: String, agentId: String, text: String, sourceAgentId: String? = nil, sourceAgentServerId: String? = nil, sessionMode: String? = nil, messageId: String? = nil, activeTurnBehavior: String? = nil, images: [CreateAgentRequestMessageImage]? = nil, attachments: JSONValue? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.text = text
        self.sourceAgentId = sourceAgentId
        self.sourceAgentServerId = sourceAgentServerId
        self.sessionMode = sessionMode
        self.messageId = messageId
        self.activeTurnBehavior = activeTurnBehavior
        self.images = images
        self.attachments = attachments
    }
}

public struct SendAgentMessageResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var accepted: Bool
    public var deliveryStatus: String = "queued"
    public var activeTurnBehavior: String?
    public var guidance: String?
    public var error: String?

    public init(requestId: String, agentId: String, accepted: Bool, activeTurnBehavior: String? = nil, guidance: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.accepted = accepted
        self.activeTurnBehavior = activeTurnBehavior
        self.guidance = guidance
        self.error = error
    }
}

public struct SendAgentMessageResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "send_agent_message_response"
    public var payload: SendAgentMessageResponseMessagePayload

    public init(payload: SendAgentMessageResponseMessagePayload) {
        self.payload = payload
    }
}

public struct CancelAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "cancel_agent_request"
    public var agentId: String
    public var requestId: String?

    public init(agentId: String, requestId: String? = nil) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct ArchiveAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "archive_agent_request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentPermissionResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_permission_response"
    public var agentId: String
    public var requestId: String
    public var response: PermissionResolution

    public init(agentId: String, requestId: String, response: PermissionResolution) {
        self.agentId = agentId
        self.requestId = requestId
        self.response = response
    }
}

public struct AgentPermissionRequestMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var request: PermissionRequest

    public init(subscriptionId: String? = nil, agentId: String, request: PermissionRequest) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.request = request
    }
}

public struct AgentPermissionRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_permission_request"
    public var payload: AgentPermissionRequestMessagePayload

    public init(payload: AgentPermissionRequestMessagePayload) {
        self.payload = payload
    }
}

public struct AgentPermissionResolvedMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var requestId: String
    public var resolution: PermissionResolution

    public init(subscriptionId: String? = nil, agentId: String, requestId: String, resolution: PermissionResolution) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.requestId = requestId
        self.resolution = resolution
    }
}

public struct AgentPermissionResolvedMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_permission_resolved"
    public var payload: AgentPermissionResolvedMessagePayload

    public init(payload: AgentPermissionResolvedMessagePayload) {
        self.payload = payload
    }
}

public struct SetAgentModeRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_mode_request"
    public var agentId: String
    public var modeId: String
    public var requestId: String

    public init(agentId: String, modeId: String, requestId: String) {
        self.agentId = agentId
        self.modeId = modeId
        self.requestId = requestId
    }
}

public struct SetAgentModelRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_model_request"
    public var agentId: String
    public var modelId: String?
    public var requestId: String

    public init(agentId: String, modelId: String? = nil, requestId: String) {
        self.agentId = agentId
        self.modelId = modelId
        self.requestId = requestId
    }
}

public struct SetAgentThinkingRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_thinking_request"
    public var agentId: String
    public var thinkingOptionId: String?
    public var requestId: String

    public init(agentId: String, thinkingOptionId: String? = nil, requestId: String) {
        self.agentId = agentId
        self.thinkingOptionId = thinkingOptionId
        self.requestId = requestId
    }
}

