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

public struct WSHelloMessageClientInfo: Codable, Sendable, Equatable {
    public var name: String?
    public var platform: String?
    public var appKind: String?
    public var osName: String?
    public var osVersion: String?
    public var deviceModel: String?
    public var browserName: String?

    public init(name: String? = nil, platform: String? = nil, appKind: String? = nil, osName: String? = nil, osVersion: String? = nil, deviceModel: String? = nil, browserName: String? = nil) {
        self.name = name
        self.platform = platform
        self.appKind = appKind
        self.osName = osName
        self.osVersion = osVersion
        self.deviceModel = deviceModel
        self.browserName = browserName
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
    public var evolvable_hello_rejection: Bool?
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
    public var timeline_rewind_operations: Bool?
    public var timeline_notifications: Bool?
    public var plugin_timeline_items: Bool?
    public var timeline_provider_switches: Bool?
    public var background_agents: Bool?
    public var projectless_workspaces: Bool?
    public var workspace_archive_warnings: Bool?
    public var browser_host: WSHelloMessageCapabilitiesBrowserHost?
    public var frame_codecs: [String]?

    public init(voice: Bool? = nil, hello_rejection: Bool? = nil, evolvable_hello_rejection: Bool? = nil, pushNotifications: Bool? = nil, explicit_event_subscriptions: Bool? = nil, all_providers: Bool? = nil, reasoning_merge_enum: Bool? = nil, selective_agent_timeline: Bool? = nil, custom_mode_icons: Bool? = nil, terminal_reflowable_snapshot: Bool? = nil, provider_subagents: Bool? = nil, project_updates: Bool? = nil, compact_provider_snapshots: Bool? = nil, provider_snapshot_references: Bool? = nil, timeline_replacement_invalidation: Bool? = nil, timeline_rewind_operations: Bool? = nil, timeline_notifications: Bool? = nil, plugin_timeline_items: Bool? = nil, timeline_provider_switches: Bool? = nil, background_agents: Bool? = nil, projectless_workspaces: Bool? = nil, workspace_archive_warnings: Bool? = nil, browser_host: WSHelloMessageCapabilitiesBrowserHost? = nil, frame_codecs: [String]? = nil) {
        self.voice = voice
        self.hello_rejection = hello_rejection
        self.evolvable_hello_rejection = evolvable_hello_rejection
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
        self.timeline_rewind_operations = timeline_rewind_operations
        self.timeline_notifications = timeline_notifications
        self.plugin_timeline_items = plugin_timeline_items
        self.timeline_provider_switches = timeline_provider_switches
        self.background_agents = background_agents
        self.projectless_workspaces = projectless_workspaces
        self.workspace_archive_warnings = workspace_archive_warnings
        self.browser_host = browser_host
        self.frame_codecs = frame_codecs
    }
}

public struct WSHelloMessage: Codable, Sendable, Equatable {
    public var type: String = "hello"
    public var sessionPermissions: [String]?
    public var routed: Bool?
    public var hostLink: Bool?
    public var producer: WSHelloMessageProducer?
    public var clientId: String
    public var clientType: String
    public var protocolVersion: Int
    public var auth: WSHelloMessageAuth?
    public var appVersion: String?
    public var clientInfo: WSHelloMessageClientInfo?
    public var capabilities: WSHelloMessageCapabilities?

    public init(sessionPermissions: [String]? = nil, routed: Bool? = nil, hostLink: Bool? = nil, producer: WSHelloMessageProducer? = nil, clientId: String, clientType: String, protocolVersion: Int, auth: WSHelloMessageAuth? = nil, appVersion: String? = nil, clientInfo: WSHelloMessageClientInfo? = nil, capabilities: WSHelloMessageCapabilities? = nil) {
        self.sessionPermissions = sessionPermissions
        self.routed = routed
        self.hostLink = hostLink
        self.producer = producer
        self.clientId = clientId
        self.clientType = clientType
        self.protocolVersion = protocolVersion
        self.auth = auth
        self.appVersion = appVersion
        self.clientInfo = clientInfo
        self.capabilities = capabilities
    }
}

public struct WSHelloRejectedMessage: Codable, Sendable, Equatable {
    public var type: String = "hello.rejected"
    public var reason: String
    public var accepts: [String]?
    public var message: String?

    public init(reason: String, accepts: [String]? = nil, message: String? = nil) {
        self.reason = reason
        self.accepts = accepts
        self.message = message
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
    public var toolPolicyEvaluation: Bool?
    public var internalAgents: Bool?
    public var internalWorkspaces: Bool?
    public var backgroundWorkspaces: Bool?
    public var backgroundAgents: Bool?
    public var providersSnapshot: Bool?
    public var connectedHosts: Bool?
    public var hostMultiplexing: Bool?
    public var usageSetting: Bool?
    public var usageSources: Bool?
    public var daemonToolsConfig: Bool?
    public var providerInstallation: Bool?
    public var providersSnapshotCwd: Bool?
    public var directorySync: Bool?
    public var workspaceLabels: Bool?
    public var archivedAgentsFilter: Bool?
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
    public var connectedClients: Bool?
    public var daemonConfigReload: Bool?
    public var daemonPasswordManagement: Bool?
    public var speechSettings: Bool?
    public var relayConfig: Bool?
    public var pushTokenRevocation: Bool?
    public var pushNotificationPreferences: Bool?
    public var plugins: Bool?
    public var pluginManagement: Bool?
    public var pluginRequired: Bool?
    public var pluginLogs: Bool?
    public var pluginGitManagement: Bool?
    public var pluginSourceInstallation: Bool?
    public var pluginSourceUpdates: Bool?
    public var pluginRegistry: Bool?
    public var pluginRegistryScorecards: Bool?
    public var pluginThemes: Bool?
    public var pluginSettings: Bool?
    public var pluginTimelineItems: Bool?
    public var pluginSubscriptions: Bool?
    public var pluginNotifications: Bool?
    public var tunnelProviders: Bool?
    public var mcpServer: Bool?
    public var mcpServerOAuth: Bool?
    public var workspaceScriptTunnels: Bool?
    public var usageReportUpdates: Bool?
    public var skillManagement: Bool?
    public var idleRuntimeCleanupSetting: Bool?
    public var resumeOnStartupSetting: Bool?
    public var metadataGenerationInstructions: Bool?
    public var terminalRestoreModes: Bool?
    public var terminalInputModeReplay: Bool?
    public var terminalSizeOwnership: Bool?
    public var terminalPaletteOwnership: Bool?
    public var discoveryQuery: Bool?
    public var terminalGraphemeWidths: Bool?
    public var rewind: Bool?
    public var timelineRewindOperations: Bool?
    public var providerSwitching: Bool?
    public var agentTimelinePromptIndex: Bool?
    public var agentHistorySearch: Bool?
    public var checkoutRefresh: Bool?
    public var workspaceMultiplicity: Bool?
    public var projectRemove: Bool?
    public var projectAdd: Bool?
    public var worktreeRestore: Bool?
    public var workspaceRecovery: Bool?
    public var workspaceArchiveUndo: Bool?
    public var workspaceArchiveList: Bool?
    public var archiveHeads: Bool?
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
    public var frameCodecs: [String]?
    public var workspaceSetupObservation: Bool?
    public var workspaceSortTimes: Bool?
    public var canonicalSubmittedPrompts: Bool?
    public var agentMessageProvenance: Bool?
    public var agentMessageBatching: Bool?
    public var agentActiveTurnBehaviors: Bool?
    public var nonAgentMessageQueue: Bool?
    public var agentMessageQueue: Bool?
    public var agentTurnIdentity: Bool?
    public var projectlessWorkspaces: Bool?
    public var workspaceArchiveWarnings: Bool?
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
    public var routedNetworkTunnel: Bool?
    public var providerShownModels: Bool?
    public var uploadedImageAttachments: Bool?

    enum CodingKeys: String, CodingKey {
        case agentRequestReceipts
        case workspaceRequestReceipts
        case creationLifecycle
        case hubAgentRpc
        case toolPolicyEvaluation
        case internalAgents
        case internalWorkspaces
        case backgroundWorkspaces
        case backgroundAgents
        case providersSnapshot
        case connectedHosts
        case hostMultiplexing
        case usageSetting
        case usageSources
        case daemonToolsConfig
        case providerInstallation
        case providersSnapshotCwd
        case directorySync
        case workspaceLabels
        case archivedAgentsFilter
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
        case connectedClients
        case daemonConfigReload
        case daemonPasswordManagement
        case speechSettings
        case relayConfig
        case pushTokenRevocation
        case pushNotificationPreferences
        case plugins
        case pluginManagement
        case pluginRequired
        case pluginLogs
        case pluginGitManagement
        case pluginSourceInstallation
        case pluginSourceUpdates
        case pluginRegistry
        case pluginRegistryScorecards
        case pluginThemes
        case pluginSettings
        case pluginTimelineItems
        case pluginSubscriptions
        case pluginNotifications
        case tunnelProviders
        case mcpServer
        case mcpServerOAuth
        case workspaceScriptTunnels
        case usageReportUpdates
        case skillManagement
        case idleRuntimeCleanupSetting
        case resumeOnStartupSetting
        case metadataGenerationInstructions
        case terminalRestoreModes = "terminal-restore-modes"
        case terminalInputModeReplay = "terminal-input-mode-replay"
        case terminalSizeOwnership = "terminal-size-ownership"
        case terminalPaletteOwnership = "terminal-palette-ownership"
        case discoveryQuery
        case terminalGraphemeWidths = "terminal-grapheme-widths"
        case rewind
        case timelineRewindOperations
        case providerSwitching
        case agentTimelinePromptIndex
        case agentHistorySearch
        case checkoutRefresh
        case workspaceMultiplicity
        case projectRemove
        case projectAdd
        case worktreeRestore
        case workspaceRecovery
        case workspaceArchiveUndo
        case workspaceArchiveList
        case archiveHeads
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
        case frameCodecs
        case workspaceSetupObservation
        case workspaceSortTimes
        case canonicalSubmittedPrompts
        case agentMessageProvenance
        case agentMessageBatching
        case agentActiveTurnBehaviors
        case nonAgentMessageQueue
        case agentMessageQueue
        case agentTurnIdentity
        case projectlessWorkspaces
        case workspaceArchiveWarnings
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
        case routedNetworkTunnel
        case providerShownModels
        case uploadedImageAttachments
    }

    public init(agentRequestReceipts: Bool? = nil, workspaceRequestReceipts: Bool? = nil, creationLifecycle: Bool? = nil, hubAgentRpc: Bool? = nil, toolPolicyEvaluation: Bool? = nil, internalAgents: Bool? = nil, internalWorkspaces: Bool? = nil, backgroundWorkspaces: Bool? = nil, backgroundAgents: Bool? = nil, providersSnapshot: Bool? = nil, connectedHosts: Bool? = nil, hostMultiplexing: Bool? = nil, usageSetting: Bool? = nil, usageSources: Bool? = nil, daemonToolsConfig: Bool? = nil, providerInstallation: Bool? = nil, providersSnapshotCwd: Bool? = nil, directorySync: Bool? = nil, workspaceLabels: Bool? = nil, archivedAgentsFilter: Bool? = nil, terminalCollection: Bool? = nil, workspaceBaseBranch: Bool? = nil, checkoutWorktreeList: Bool? = nil, worktreeRefActions: Bool? = nil, workspaceSetupRun: Bool? = nil, workspaceTerminals: Bool? = nil, checkoutForgeSetAutoMerge: Bool? = nil, checkoutGithubSetAutoMerge: Bool? = nil, githubCheckDetails: Bool? = nil, forgeCheckDetails: Bool? = nil, forgeSearch: Bool? = nil, daemonStatusRpc: Bool? = nil, tailscale: Bool? = nil, connectedClients: Bool? = nil, daemonConfigReload: Bool? = nil, daemonPasswordManagement: Bool? = nil, speechSettings: Bool? = nil, relayConfig: Bool? = nil, pushTokenRevocation: Bool? = nil, pushNotificationPreferences: Bool? = nil, plugins: Bool? = nil, pluginManagement: Bool? = nil, pluginRequired: Bool? = nil, pluginLogs: Bool? = nil, pluginGitManagement: Bool? = nil, pluginSourceInstallation: Bool? = nil, pluginSourceUpdates: Bool? = nil, pluginRegistry: Bool? = nil, pluginRegistryScorecards: Bool? = nil, pluginThemes: Bool? = nil, pluginSettings: Bool? = nil, pluginTimelineItems: Bool? = nil, pluginSubscriptions: Bool? = nil, pluginNotifications: Bool? = nil, tunnelProviders: Bool? = nil, mcpServer: Bool? = nil, mcpServerOAuth: Bool? = nil, workspaceScriptTunnels: Bool? = nil, usageReportUpdates: Bool? = nil, skillManagement: Bool? = nil, idleRuntimeCleanupSetting: Bool? = nil, resumeOnStartupSetting: Bool? = nil, metadataGenerationInstructions: Bool? = nil, terminalRestoreModes: Bool? = nil, terminalInputModeReplay: Bool? = nil, terminalSizeOwnership: Bool? = nil, terminalPaletteOwnership: Bool? = nil, discoveryQuery: Bool? = nil, terminalGraphemeWidths: Bool? = nil, rewind: Bool? = nil, timelineRewindOperations: Bool? = nil, providerSwitching: Bool? = nil, agentTimelinePromptIndex: Bool? = nil, agentHistorySearch: Bool? = nil, checkoutRefresh: Bool? = nil, workspaceMultiplicity: Bool? = nil, projectRemove: Bool? = nil, projectAdd: Bool? = nil, worktreeRestore: Bool? = nil, workspaceRecovery: Bool? = nil, workspaceArchiveUndo: Bool? = nil, workspaceArchiveList: Bool? = nil, archiveHeads: Bool? = nil, workspaceFileEditing: Bool? = nil, fileByteWrites: Bool? = nil, providerUsageList: Bool? = nil, agentDetach: Bool? = nil, agentThinkingUpdate: Bool? = nil, daemonDiagnostics: Bool? = nil, daemonSelfUpdate: Bool? = nil, terminalsSurviveRestart: Bool? = nil, agentForkContext: Bool? = nil, agentForkContextCursor: Bool? = nil, providerSubagents: Bool? = nil, agentBackgroundWork: Bool? = nil, agentBackgroundWorkStop: Bool? = nil, projectedSubagentTimeline: Bool? = nil, wholeTurnTimeline: Bool? = nil, providerSubagentNesting: Bool? = nil, workspacePinning: Bool? = nil, workspaceMarkUnread: Bool? = nil, hubRelationship: Bool? = nil, relayProtectedSecurity: Bool? = nil, projectGithubClone: Bool? = nil, workspaceGithubRepositorySearch: Bool? = nil, projectCreateDirectory: Bool? = nil, projectList: Bool? = nil, projectSuggestions: Bool? = nil, commitsList: Bool? = nil, commitBaseClassification: Bool? = nil, providerRemoval: Bool? = nil, hopliteProvider: Bool? = nil, fxProvider: Bool? = nil, gooseProvider: Bool? = nil, hermesProvider: Bool? = nil, importSessionWorkspaceTarget: Bool? = nil, importSessionSearch: Bool? = nil, forgeProviders: Bool? = nil, selectiveAgentTimeline: Bool? = nil, timelineFreshnessCheck: Bool? = nil, explicitEventSubscriptions: Bool? = nil, ownedSubscriptions: Bool? = nil, providerOptionControls: Bool? = nil, entityMetadata: Bool? = nil, diffSubscription: Bool? = nil, binaryChunkingV1: Bool? = nil, frameCodecs: [String]? = nil, workspaceSetupObservation: Bool? = nil, workspaceSortTimes: Bool? = nil, canonicalSubmittedPrompts: Bool? = nil, agentMessageProvenance: Bool? = nil, agentMessageBatching: Bool? = nil, agentActiveTurnBehaviors: Bool? = nil, nonAgentMessageQueue: Bool? = nil, agentMessageQueue: Bool? = nil, agentTurnIdentity: Bool? = nil, projectlessWorkspaces: Bool? = nil, workspaceArchiveWarnings: Bool? = nil, stableProjectIdentity: Bool? = nil, workspaceScriptManagement: Bool? = nil, projectCustomIcon: Bool? = nil, fsEntryOps: Bool? = nil, fsEntryDuplicate: Bool? = nil, checkoutDiscardChanges: Bool? = nil, checkoutDiffAll: Bool? = nil, agentProfiles: Bool? = nil, agentConfigApply: Bool? = nil, networkTunnel: Bool? = nil, routedNetworkTunnel: Bool? = nil, providerShownModels: Bool? = nil, uploadedImageAttachments: Bool? = nil) {
        self.agentRequestReceipts = agentRequestReceipts
        self.workspaceRequestReceipts = workspaceRequestReceipts
        self.creationLifecycle = creationLifecycle
        self.hubAgentRpc = hubAgentRpc
        self.toolPolicyEvaluation = toolPolicyEvaluation
        self.internalAgents = internalAgents
        self.internalWorkspaces = internalWorkspaces
        self.backgroundWorkspaces = backgroundWorkspaces
        self.backgroundAgents = backgroundAgents
        self.providersSnapshot = providersSnapshot
        self.connectedHosts = connectedHosts
        self.hostMultiplexing = hostMultiplexing
        self.usageSetting = usageSetting
        self.usageSources = usageSources
        self.daemonToolsConfig = daemonToolsConfig
        self.providerInstallation = providerInstallation
        self.providersSnapshotCwd = providersSnapshotCwd
        self.directorySync = directorySync
        self.workspaceLabels = workspaceLabels
        self.archivedAgentsFilter = archivedAgentsFilter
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
        self.connectedClients = connectedClients
        self.daemonConfigReload = daemonConfigReload
        self.daemonPasswordManagement = daemonPasswordManagement
        self.speechSettings = speechSettings
        self.relayConfig = relayConfig
        self.pushTokenRevocation = pushTokenRevocation
        self.pushNotificationPreferences = pushNotificationPreferences
        self.plugins = plugins
        self.pluginManagement = pluginManagement
        self.pluginRequired = pluginRequired
        self.pluginLogs = pluginLogs
        self.pluginGitManagement = pluginGitManagement
        self.pluginSourceInstallation = pluginSourceInstallation
        self.pluginSourceUpdates = pluginSourceUpdates
        self.pluginRegistry = pluginRegistry
        self.pluginRegistryScorecards = pluginRegistryScorecards
        self.pluginThemes = pluginThemes
        self.pluginSettings = pluginSettings
        self.pluginTimelineItems = pluginTimelineItems
        self.pluginSubscriptions = pluginSubscriptions
        self.pluginNotifications = pluginNotifications
        self.tunnelProviders = tunnelProviders
        self.mcpServer = mcpServer
        self.mcpServerOAuth = mcpServerOAuth
        self.workspaceScriptTunnels = workspaceScriptTunnels
        self.usageReportUpdates = usageReportUpdates
        self.skillManagement = skillManagement
        self.idleRuntimeCleanupSetting = idleRuntimeCleanupSetting
        self.resumeOnStartupSetting = resumeOnStartupSetting
        self.metadataGenerationInstructions = metadataGenerationInstructions
        self.terminalRestoreModes = terminalRestoreModes
        self.terminalInputModeReplay = terminalInputModeReplay
        self.terminalSizeOwnership = terminalSizeOwnership
        self.terminalPaletteOwnership = terminalPaletteOwnership
        self.discoveryQuery = discoveryQuery
        self.terminalGraphemeWidths = terminalGraphemeWidths
        self.rewind = rewind
        self.timelineRewindOperations = timelineRewindOperations
        self.providerSwitching = providerSwitching
        self.agentTimelinePromptIndex = agentTimelinePromptIndex
        self.agentHistorySearch = agentHistorySearch
        self.checkoutRefresh = checkoutRefresh
        self.workspaceMultiplicity = workspaceMultiplicity
        self.projectRemove = projectRemove
        self.projectAdd = projectAdd
        self.worktreeRestore = worktreeRestore
        self.workspaceRecovery = workspaceRecovery
        self.workspaceArchiveUndo = workspaceArchiveUndo
        self.workspaceArchiveList = workspaceArchiveList
        self.archiveHeads = archiveHeads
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
        self.frameCodecs = frameCodecs
        self.workspaceSetupObservation = workspaceSetupObservation
        self.workspaceSortTimes = workspaceSortTimes
        self.canonicalSubmittedPrompts = canonicalSubmittedPrompts
        self.agentMessageProvenance = agentMessageProvenance
        self.agentMessageBatching = agentMessageBatching
        self.agentActiveTurnBehaviors = agentActiveTurnBehaviors
        self.nonAgentMessageQueue = nonAgentMessageQueue
        self.agentMessageQueue = agentMessageQueue
        self.agentTurnIdentity = agentTurnIdentity
        self.projectlessWorkspaces = projectlessWorkspaces
        self.workspaceArchiveWarnings = workspaceArchiveWarnings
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
        self.routedNetworkTunnel = routedNetworkTunnel
        self.providerShownModels = providerShownModels
        self.uploadedImageAttachments = uploadedImageAttachments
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
    public var passwordConfigured: Bool?
    public var passwordManagedByEnv: Bool?
    public var localCredentialAuth: Bool?
    public var capabilities: JSONValue?
    public var features: ServerInfoStatusPayloadFeatures?

    public init(protocolVersion: Int? = nil, serverId: String, hostname: JSONValue? = nil, version: JSONValue? = nil, machineKind: String? = nil, sourceId: String? = nil, permissions: [String]? = nil, desktopManaged: Bool? = nil, passwordConfigured: Bool? = nil, passwordManagedByEnv: Bool? = nil, localCredentialAuth: Bool? = nil, capabilities: JSONValue? = nil, features: ServerInfoStatusPayloadFeatures? = nil) {
        self.protocolVersion = protocolVersion
        self.serverId = serverId
        self.hostname = hostname
        self.version = version
        self.machineKind = machineKind
        self.sourceId = sourceId
        self.permissions = permissions
        self.desktopManaged = desktopManaged
        self.passwordConfigured = passwordConfigured
        self.passwordManagedByEnv = passwordManagedByEnv
        self.localCredentialAuth = localCredentialAuth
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
    public var heartbeatCount: Int?

    public init(count: Int, runningCount: Int? = nil, heartbeatCount: Int? = nil) {
        self.count = count
        self.runningCount = runningCount
        self.heartbeatCount = heartbeatCount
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
    public var isUnattended: Bool?

    public init(id: String, label: String, description: String? = nil, icon: String? = nil, colorTier: String? = nil, isUnattended: Bool? = nil) {
        self.id = id
        self.label = label
        self.description = description
        self.icon = icon
        self.colorTier = colorTier
        self.isUnattended = isUnattended
    }
}

public struct PermissionRequestMcp: Codable, Sendable, Equatable {
    public var server: String
    public var tool: String

    public init(server: String, tool: String) {
        self.server = server
        self.tool = tool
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
    public var mcp: PermissionRequestMcp?
    public var kind: String
    public var title: String?
    public var description: String?
    public var input: [String: JSONValue]?
    public var detail: ToolDetail?
    public var suggestions: [[String: JSONValue]]?
    public var actions: [PermissionRequestAction]?
    public var metadata: [String: JSONValue]?

    public init(id: String, provider: String, name: String, mcp: PermissionRequestMcp? = nil, kind: String, title: String? = nil, description: String? = nil, input: [String: JSONValue]? = nil, detail: ToolDetail? = nil, suggestions: [[String: JSONValue]]? = nil, actions: [PermissionRequestAction]? = nil, metadata: [String: JSONValue]? = nil) {
        self.id = id
        self.provider = provider
        self.name = name
        self.mcp = mcp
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
    public var waitingOn: Int?
    public var localWaitingOn: Int?
    public var activeTurn: AgentSnapshotActiveTurn?
    public var nextTurnPending: Bool?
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

    public init(id: String, provider: String, cwd: String, workspaceId: String? = nil, model: String? = nil, features: [AgentSnapshotFeature]? = nil, options: [String: JSONValue]? = nil, controls: [AgentSnapshotControl]? = nil, thinkingOptionId: String? = nil, effectiveThinkingOptionId: String? = nil, createdAt: String, updatedAt: String, lastUserMessageAt: String? = nil, status: String, backgroundWork: AgentSnapshotBackgroundWork? = nil, waitingOn: Int? = nil, localWaitingOn: Int? = nil, activeTurn: AgentSnapshotActiveTurn? = nil, nextTurnPending: Bool? = nil, capabilities: AgentSnapshotCapabilities, currentModeId: String? = nil, availableModes: [AgentSnapshotAvailableMode], pendingPermissions: [PermissionRequest], persistence: AgentSnapshotPersistence? = nil, runtimeInfo: AgentSnapshotRuntimeInfo? = nil, usageScopeKey: String? = nil, lastUsage: AgentSnapshotLastUsage? = nil, sessionMetrics: [AgentSnapshotSessionMetric]? = nil, lastError: String? = nil, title: String? = nil, labels: [String: String]? = nil, metadata: [String: JSONValue]? = nil, requiresAttention: Bool? = nil, attentionReason: String? = nil, attentionTimestamp: String? = nil, archivedAt: String? = nil, providerUnavailable: Bool? = nil, `internal`: Bool? = nil, background: Bool? = nil) {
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
        self.waitingOn = waitingOn
        self.localWaitingOn = localWaitingOn
        self.activeTurn = activeTurn
        self.nextTurnPending = nextTurnPending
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
    public var query: String?
    public var workspaceId: String?
    public var cwd: String?
    public var labels: [String: String]?
    public var projectKeys: [String]?
    public var statuses: [String]?
    public var includeArchived: Bool?
    public var archivedOnly: Bool?
    public var excludeSubagents: Bool?
    public var requiresAttention: Bool?
    public var thinkingOptionId: String?
    public var includeInternal: Bool?
    public var includeBackground: Bool?

    public init(query: String? = nil, workspaceId: String? = nil, cwd: String? = nil, labels: [String: String]? = nil, projectKeys: [String]? = nil, statuses: [String]? = nil, includeArchived: Bool? = nil, archivedOnly: Bool? = nil, excludeSubagents: Bool? = nil, requiresAttention: Bool? = nil, thinkingOptionId: String? = nil, includeInternal: Bool? = nil, includeBackground: Bool? = nil) {
        self.query = query
        self.workspaceId = workspaceId
        self.cwd = cwd
        self.labels = labels
        self.projectKeys = projectKeys
        self.statuses = statuses
        self.includeArchived = includeArchived
        self.archivedOnly = archivedOnly
        self.excludeSubagents = excludeSubagents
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
    public var order: String?
    public var sort: [FetchAgentsRequestMessageSortItem]?
    public var page: FetchAgentsRequestMessagePage?
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: FetchAgentsRequestMessageSync?

    public init(requestId: String, scope: String? = nil, includeBackground: Bool? = nil, filter: FetchAgentsRequestMessageFilter? = nil, order: String? = nil, sort: [FetchAgentsRequestMessageSortItem]? = nil, page: FetchAgentsRequestMessagePage? = nil, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: FetchAgentsRequestMessageSync? = nil) {
        self.requestId = requestId
        self.scope = scope
        self.includeBackground = includeBackground
        self.filter = filter
        self.order = order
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
    public var project: AgentEntryProject?
    public var searchScore: Double?
    public var searchMatches: [AgentEntrySearchMatche]?
    public var syncSeq: Int?

    public init(agent: AgentSnapshot, project: AgentEntryProject? = nil, searchScore: Double? = nil, searchMatches: [AgentEntrySearchMatche]? = nil, syncSeq: Int? = nil) {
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
    public var totalCount: Int?

    public init(nextCursor: String? = nil, prevCursor: String? = nil, hasMore: Bool, totalCount: Int? = nil) {
        self.nextCursor = nextCursor
        self.prevCursor = prevCursor
        self.hasMore = hasMore
        self.totalCount = totalCount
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
    public var nextTurnPending: Bool?

    public init(provider: String, turnId: String? = nil, usage: AgentSnapshotLastUsage? = nil, metrics: [AgentSnapshotSessionMetric]? = nil, nextTurnPending: Bool? = nil) {
        self.provider = provider
        self.turnId = turnId
        self.usage = usage
        self.metrics = metrics
        self.nextTurnPending = nextTurnPending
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
    public var nextTurnPending: Bool?

    public init(provider: String, turnId: String? = nil, reason: String, nextTurnPending: Bool? = nil) {
        self.provider = provider
        self.turnId = turnId
        self.reason = reason
        self.nextTurnPending = nextTurnPending
    }
}

public struct TimelineItemUserMessageImage: Codable, Sendable, Equatable {
    public var id: String
    public var fileName: String
    public var mimeType: String
    public var size: Int
    public var path: String

    public init(id: String, fileName: String, mimeType: String, size: Int, path: String) {
        self.id = id
        self.fileName = fileName
        self.mimeType = mimeType
        self.size = size
        self.path = path
    }
}

public struct TimelineItemUserMessage: Codable, Sendable, Equatable {
    public var type: String = "user_message"
    public var text: String
    public var messageId: String?
    public var clientMessageId: String?
    public var images: [TimelineItemUserMessageImage]?

    public init(text: String, messageId: String? = nil, clientMessageId: String? = nil, images: [TimelineItemUserMessageImage]? = nil) {
        self.text = text
        self.messageId = messageId
        self.clientMessageId = clientMessageId
        self.images = images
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
    public var mcp: PermissionRequestMcp?
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "running"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, mcp: PermissionRequestMcp? = nil, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.mcp = mcp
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
    public var mcp: PermissionRequestMcp?
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "completed"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, mcp: PermissionRequestMcp? = nil, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.mcp = mcp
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
    public var mcp: PermissionRequestMcp?
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "failed"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, mcp: PermissionRequestMcp? = nil, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.mcp = mcp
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
    public var mcp: PermissionRequestMcp?
    public var detail: ToolDetail
    public var metadata: [String: JSONValue]?
    public var status: String = "canceled"
    public var error: JSONValue

    public init(agentMessage: ToolCallRunningAgentMessage? = nil, callId: String, name: String, mcp: PermissionRequestMcp? = nil, detail: ToolDetail, metadata: [String: JSONValue]? = nil, error: JSONValue) {
        self.agentMessage = agentMessage
        self.callId = callId
        self.name = name
        self.mcp = mcp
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

public struct TimelineItemProviderSwitchContext: Codable, Sendable, Equatable {
    public var includedItems: Int
    public var truncated: Bool
    public var charCount: Int
    public var budgetChars: Int
    public var omittedReasons: [String]?

    public init(includedItems: Int, truncated: Bool, charCount: Int, budgetChars: Int, omittedReasons: [String]? = nil) {
        self.includedItems = includedItems
        self.truncated = truncated
        self.charCount = charCount
        self.budgetChars = budgetChars
        self.omittedReasons = omittedReasons
    }
}

public struct TimelineItemProviderSwitch: Codable, Sendable, Equatable {
    public var type: String = "provider_switch"
    public var fromProvider: String
    public var toProvider: String
    public var fromModel: String?
    public var toModel: String?
    public var fromSessionId: String?
    public var toSessionId: String?
    public var context: TimelineItemProviderSwitchContext

    public init(fromProvider: String, toProvider: String, fromModel: String? = nil, toModel: String? = nil, fromSessionId: String? = nil, toSessionId: String? = nil, context: TimelineItemProviderSwitchContext) {
        self.fromProvider = fromProvider
        self.toProvider = toProvider
        self.fromModel = fromModel
        self.toModel = toModel
        self.fromSessionId = fromSessionId
        self.toSessionId = toSessionId
        self.context = context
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
    case providerSwitch(TimelineItemProviderSwitch)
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
        case "provider_switch":
            if let v = try? TimelineItemProviderSwitch(from: decoder) { self = .providerSwitch(v) } else { self = .unrecognized(raw) }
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
        case .providerSwitch(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct StreamEventTimeline: Codable, Sendable, Equatable {
    public var type: String = "timeline"
    public var provider: String
    public var item: TimelineItem
    public var turnId: String?
    public var turnMetrics: [AgentSnapshotSessionMetric]?

    public init(provider: String, item: TimelineItem, turnId: String? = nil, turnMetrics: [AgentSnapshotSessionMetric]? = nil) {
        self.provider = provider
        self.item = item
        self.turnId = turnId
        self.turnMetrics = turnMetrics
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

public struct FetchAgentTimelineResponseMessagePayloadRetirement: Codable, Sendable, Equatable {
    public var seq: Int
    public var retireFromSeq: Int

    public init(seq: Int, retireFromSeq: Int) {
        self.seq = seq
        self.retireFromSeq = retireFromSeq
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
    public var retirements: [FetchAgentTimelineResponseMessagePayloadRetirement]?
    public var activeSegmentStartSeq: Int?
    public var error: String?

    public init(requestId: String, agentId: String, agent: AgentSnapshot? = nil, direction: String, projection: String, epoch: String, reset: Bool, staleCursor: Bool, gap: Bool, window: FetchAgentTimelineResponseMessagePayloadWindow, startCursor: FetchAgentTimelineRequestMessageCursor? = nil, endCursor: FetchAgentTimelineRequestMessageCursor? = nil, hasOlder: Bool, hasNewer: Bool, mergeWindow: Bool? = nil, entries: [TimelineEntry], retirements: [FetchAgentTimelineResponseMessagePayloadRetirement]? = nil, activeSegmentStartSeq: Int? = nil, error: String? = nil) {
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
        self.retirements = retirements
        self.activeSegmentStartSeq = activeSegmentStartSeq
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

public struct CreateAgentRequestMessageConfigToolPolicyPreapprovedItemMcp: Codable, Sendable, Equatable {
    public var kind: String = "mcp"
    public var server: String
    public var tool: String

    public init(server: String, tool: String) {
        self.server = server
        self.tool = tool
    }
}

public struct CreateAgentRequestMessageConfigToolPolicyPreapprovedItemTool: Codable, Sendable, Equatable {
    public var kind: String = "tool"
    public var name: String

    public init(name: String) {
        self.name = name
    }
}

public enum CreateAgentRequestMessageConfigToolPolicyPreapprovedItem: Codable, Sendable, Equatable {
    case mcp(CreateAgentRequestMessageConfigToolPolicyPreapprovedItemMcp)
    case tool(CreateAgentRequestMessageConfigToolPolicyPreapprovedItemTool)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "mcp":
            if let v = try? CreateAgentRequestMessageConfigToolPolicyPreapprovedItemMcp(from: decoder) { self = .mcp(v) } else { self = .unrecognized(raw) }
        case "tool":
            if let v = try? CreateAgentRequestMessageConfigToolPolicyPreapprovedItemTool(from: decoder) { self = .tool(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .mcp(let v): try v.encode(to: encoder)
        case .tool(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct CreateAgentRequestMessageConfigToolPolicy: Codable, Sendable, Equatable {
    public var preapproved: [CreateAgentRequestMessageConfigToolPolicyPreapprovedItem]
    public var unmatched: String?
    public var denyMessage: String?

    public init(preapproved: [CreateAgentRequestMessageConfigToolPolicyPreapprovedItem], unmatched: String? = nil, denyMessage: String? = nil) {
        self.preapproved = preapproved
        self.unmatched = unmatched
        self.denyMessage = denyMessage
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
    public var messageId: String?
    public var activeTurnBehavior: String?
    public var guidance: String?
    public var error: String?

    public init(requestId: String, agentId: String, accepted: Bool, messageId: String? = nil, activeTurnBehavior: String? = nil, guidance: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.accepted = accepted
        self.messageId = messageId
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
    public var expectedProvider: String?
    public var requestId: String

    public init(agentId: String, modeId: String, expectedProvider: String? = nil, requestId: String) {
        self.agentId = agentId
        self.modeId = modeId
        self.expectedProvider = expectedProvider
        self.requestId = requestId
    }
}

public struct SetAgentModelRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_model_request"
    public var agentId: String
    public var modelId: String?
    public var expectedProvider: String?
    public var requestId: String

    public init(agentId: String, modelId: String? = nil, expectedProvider: String? = nil, requestId: String) {
        self.agentId = agentId
        self.modelId = modelId
        self.expectedProvider = expectedProvider
        self.requestId = requestId
    }
}

public struct SetAgentThinkingRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_thinking_request"
    public var agentId: String
    public var thinkingOptionId: String?
    public var expectedProvider: String?
    public var requestId: String

    public init(agentId: String, thinkingOptionId: String? = nil, expectedProvider: String? = nil, requestId: String) {
        self.agentId = agentId
        self.thinkingOptionId = thinkingOptionId
        self.expectedProvider = expectedProvider
        self.requestId = requestId
    }
}

public struct UpdateAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "update_agent_request"
    public var agentId: String
    public var name: String?
    public var labels: [String: String]?
    public var requestId: String

    public init(agentId: String, name: String? = nil, labels: [String: String]? = nil, requestId: String) {
        self.agentId = agentId
        self.name = name
        self.labels = labels
        self.requestId = requestId
    }
}

public struct UpdateAgentResponseMessagePayloadNoticeInfo: Codable, Sendable, Equatable {
    public var type: String = "info"
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public struct UpdateAgentResponseMessagePayloadNoticeWarning: Codable, Sendable, Equatable {
    public var type: String = "warning"
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public enum UpdateAgentResponseMessagePayloadNotice: Codable, Sendable, Equatable {
    case info(UpdateAgentResponseMessagePayloadNoticeInfo)
    case warning(UpdateAgentResponseMessagePayloadNoticeWarning)
    case error(TimelineItemError)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "info":
            if let v = try? UpdateAgentResponseMessagePayloadNoticeInfo(from: decoder) { self = .info(v) } else { self = .unrecognized(raw) }
        case "warning":
            if let v = try? UpdateAgentResponseMessagePayloadNoticeWarning(from: decoder) { self = .warning(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? TimelineItemError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .info(let v): try v.encode(to: encoder)
        case .warning(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct UpdateAgentResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var accepted: Bool
    public var error: String?
    public var notice: UpdateAgentResponseMessagePayloadNotice?

    public init(requestId: String, agentId: String, accepted: Bool, error: String? = nil, notice: UpdateAgentResponseMessagePayloadNotice? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.accepted = accepted
        self.error = error
        self.notice = notice
    }
}

public struct UpdateAgentResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "update_agent_response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct RefreshAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "refresh_agent_request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct ImportAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "import_agent_request"
    public var provider: String?
    public var providerId: String?
    public var sessionId: String?
    public var providerHandleId: String?
    public var cwd: String?
    public var workspaceId: String?
    public var newWorkspace: Bool?
    public var labels: [String: String]?
    public var requestId: String

    public init(provider: String? = nil, providerId: String? = nil, sessionId: String? = nil, providerHandleId: String? = nil, cwd: String? = nil, workspaceId: String? = nil, newWorkspace: Bool? = nil, labels: [String: String]? = nil, requestId: String) {
        self.provider = provider
        self.providerId = providerId
        self.sessionId = sessionId
        self.providerHandleId = providerHandleId
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.newWorkspace = newWorkspace
        self.labels = labels
        self.requestId = requestId
    }
}

public struct DeleteAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "delete_agent_request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct ClearAgentAttentionMessage: Codable, Sendable, Equatable {
    public var type: String = "clear_agent_attention"
    public var agentId: JSONValue
    public var requestId: String?

    public init(agentId: JSONValue, requestId: String? = nil) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct SetAgentFeatureRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_feature_request"
    public var agentId: String
    public var featureId: String
    public var value: JSONValue
    public var expectedProvider: String?
    public var requestId: String

    public init(agentId: String, featureId: String, value: JSONValue, expectedProvider: String? = nil, requestId: String) {
        self.agentId = agentId
        self.featureId = featureId
        self.value = value
        self.expectedProvider = expectedProvider
        self.requestId = requestId
    }
}

public struct SetAgentFeatureResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_feature_response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ListCommandsRequestDraftConfig: Codable, Sendable, Equatable {
    public var provider: String
    public var cwd: String
    public var modeId: String?
    public var model: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var providerOptions: [String: JSONValue]?

    public init(provider: String, cwd: String, modeId: String? = nil, model: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, providerOptions: [String: JSONValue]? = nil) {
        self.provider = provider
        self.cwd = cwd
        self.modeId = modeId
        self.model = model
        self.thinkingOptionId = thinkingOptionId
        self.featureValues = featureValues
        self.providerOptions = providerOptions
    }
}

public struct ListCommandsRequest: Codable, Sendable, Equatable {
    public var type: String = "list_commands_request"
    public var agentId: String
    public var draftConfig: ListCommandsRequestDraftConfig?
    public var requestId: String

    public init(agentId: String, draftConfig: ListCommandsRequestDraftConfig? = nil, requestId: String) {
        self.agentId = agentId
        self.draftConfig = draftConfig
        self.requestId = requestId
    }
}

public struct ListCommandsResponsePayloadCommand: Codable, Sendable, Equatable {
    public var name: String
    public var description: String
    public var argumentHint: String
    public var kind: String?

    public init(name: String, description: String, argumentHint: String, kind: String? = nil) {
        self.name = name
        self.description = description
        self.argumentHint = argumentHint
        self.kind = kind
    }
}

public struct ListCommandsResponsePayload: Codable, Sendable, Equatable {
    public var agentId: String
    public var commands: [ListCommandsResponsePayloadCommand]
    public var error: String?
    public var requestId: String

    public init(agentId: String, commands: [ListCommandsResponsePayloadCommand], error: String? = nil, requestId: String) {
        self.agentId = agentId
        self.commands = commands
        self.error = error
        self.requestId = requestId
    }
}

public struct ListCommandsResponse: Codable, Sendable, Equatable {
    public var type: String = "list_commands_response"
    public var payload: ListCommandsResponsePayload

    public init(payload: ListCommandsResponsePayload) {
        self.payload = payload
    }
}

public struct AgentForkContextRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.fork_context.request"
    public var agentId: String
    public var boundaryCursor: FetchAgentTimelineRequestMessageCursor?
    public var boundaryMessageId: String?
    public var requestId: String

    public init(agentId: String, boundaryCursor: FetchAgentTimelineRequestMessageCursor? = nil, boundaryMessageId: String? = nil, requestId: String) {
        self.agentId = agentId
        self.boundaryCursor = boundaryCursor
        self.boundaryMessageId = boundaryMessageId
        self.requestId = requestId
    }
}

public struct AgentForkContextResponseMessagePayloadAttachmentExternalResource: Codable, Sendable, Equatable {
    public var provider: String
    public var providerLabel: String
    public var resourceType: String
    public var id: String
    public var identifier: String
    public var title: String
    public var url: String

    public init(provider: String, providerLabel: String, resourceType: String, id: String, identifier: String, title: String, url: String) {
        self.provider = provider
        self.providerLabel = providerLabel
        self.resourceType = resourceType
        self.id = id
        self.identifier = identifier
        self.title = title
        self.url = url
    }
}

public struct AgentForkContextResponseMessagePayloadAttachment: Codable, Sendable, Equatable {
    public var type: String = "text"
    public var mimeType: String = "text/plain"
    public var contextKind: String?
    public var title: String?
    public var text: String
    public var externalResource: AgentForkContextResponseMessagePayloadAttachmentExternalResource?

    public init(contextKind: String? = nil, title: String? = nil, text: String, externalResource: AgentForkContextResponseMessagePayloadAttachmentExternalResource? = nil) {
        self.contextKind = contextKind
        self.title = title
        self.text = text
        self.externalResource = externalResource
    }
}

public struct AgentForkContextResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var attachment: AgentForkContextResponseMessagePayloadAttachment?
    public var itemCount: Int
    public var boundaryMessageId: String?
    public var boundaryCursor: FetchAgentTimelineRequestMessageCursor?
    public var error: String?

    public init(requestId: String, agentId: String, attachment: AgentForkContextResponseMessagePayloadAttachment? = nil, itemCount: Int, boundaryMessageId: String? = nil, boundaryCursor: FetchAgentTimelineRequestMessageCursor? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.attachment = attachment
        self.itemCount = itemCount
        self.boundaryMessageId = boundaryMessageId
        self.boundaryCursor = boundaryCursor
        self.error = error
    }
}

public struct AgentForkContextResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.fork_context.response"
    public var payload: AgentForkContextResponseMessagePayload

    public init(payload: AgentForkContextResponseMessagePayload) {
        self.payload = payload
    }
}

public struct GetProvidersSnapshotRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "get_providers_snapshot_request"
    public var cwd: String?
    public var ifNoneMatch: String?
    public var knownHashes: [String]?
    public var requestId: String

    public init(cwd: String? = nil, ifNoneMatch: String? = nil, knownHashes: [String]? = nil, requestId: String) {
        self.cwd = cwd
        self.ifNoneMatch = ifNoneMatch
        self.knownHashes = knownHashes
        self.requestId = requestId
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadEntryModel: Codable, Sendable, Equatable {
    public var provider: String
    public var id: String
    public var aliases: [String]?
    public var isSelectable: Bool?
    public var label: String
    public var description: String?
    public var isDefault: Bool?
    public var metadata: [String: JSONValue]?
    public var contextWindowMaxTokens: Double?
    public var thinkingOptions: [AgentSnapshotFeatureSelectOption]?
    public var defaultThinkingOptionId: String?
    public var legacy: Bool?

    public init(provider: String, id: String, aliases: [String]? = nil, isSelectable: Bool? = nil, label: String, description: String? = nil, isDefault: Bool? = nil, metadata: [String: JSONValue]? = nil, contextWindowMaxTokens: Double? = nil, thinkingOptions: [AgentSnapshotFeatureSelectOption]? = nil, defaultThinkingOptionId: String? = nil, legacy: Bool? = nil) {
        self.provider = provider
        self.id = id
        self.aliases = aliases
        self.isSelectable = isSelectable
        self.label = label
        self.description = description
        self.isDefault = isDefault
        self.metadata = metadata
        self.contextWindowMaxTokens = contextWindowMaxTokens
        self.thinkingOptions = thinkingOptions
        self.defaultThinkingOptionId = defaultThinkingOptionId
        self.legacy = legacy
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadEntry: Codable, Sendable, Equatable {
    public var provider: String
    public var status: String
    public var enabled: Bool?
    public var source: String?
    public var error: String?
    public var models: [GetProvidersSnapshotResponseMessagePayloadEntryModel]?
    public var modes: [AgentSnapshotAvailableMode]?
    public var fetchedAt: String?
    public var label: String?
    public var description: String?
    public var iconSvg: String?
    public var docsUrl: String?
    public var defaultModeId: String?
    public var launchWrap: Bool?
    public var shownModels: [String]?

    public init(provider: String, status: String, enabled: Bool? = nil, source: String? = nil, error: String? = nil, models: [GetProvidersSnapshotResponseMessagePayloadEntryModel]? = nil, modes: [AgentSnapshotAvailableMode]? = nil, fetchedAt: String? = nil, label: String? = nil, description: String? = nil, iconSvg: String? = nil, docsUrl: String? = nil, defaultModeId: String? = nil, launchWrap: Bool? = nil, shownModels: [String]? = nil) {
        self.provider = provider
        self.status = status
        self.enabled = enabled
        self.source = source
        self.error = error
        self.models = models
        self.modes = modes
        self.fetchedAt = fetchedAt
        self.label = label
        self.description = description
        self.iconSvg = iconSvg
        self.docsUrl = docsUrl
        self.defaultModeId = defaultModeId
        self.launchWrap = launchWrap
        self.shownModels = shownModels
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntryModel: Codable, Sendable, Equatable {
    public var id: String
    public var aliases: [String]?
    public var isSelectable: Bool?
    public var label: String
    public var description: String?
    public var isDefault: Bool?
    public var metadata: [String: JSONValue]?
    public var contextWindowMaxTokens: Double?
    public var defaultThinkingOptionId: String?
    public var legacy: Bool?
    public var thinkingSet: Int?

    public init(id: String, aliases: [String]? = nil, isSelectable: Bool? = nil, label: String, description: String? = nil, isDefault: Bool? = nil, metadata: [String: JSONValue]? = nil, contextWindowMaxTokens: Double? = nil, defaultThinkingOptionId: String? = nil, legacy: Bool? = nil, thinkingSet: Int? = nil) {
        self.id = id
        self.aliases = aliases
        self.isSelectable = isSelectable
        self.label = label
        self.description = description
        self.isDefault = isDefault
        self.metadata = metadata
        self.contextWindowMaxTokens = contextWindowMaxTokens
        self.defaultThinkingOptionId = defaultThinkingOptionId
        self.legacy = legacy
        self.thinkingSet = thinkingSet
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntry: Codable, Sendable, Equatable {
    public var provider: String
    public var status: String
    public var enabled: Bool?
    public var source: String?
    public var error: String?
    public var modes: [AgentSnapshotAvailableMode]?
    public var fetchedAt: String?
    public var label: String?
    public var description: String?
    public var iconSvg: String?
    public var docsUrl: String?
    public var defaultModeId: String?
    public var launchWrap: Bool?
    public var shownModels: [String]?
    public var models: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntryModel]?

    public init(provider: String, status: String, enabled: Bool? = nil, source: String? = nil, error: String? = nil, modes: [AgentSnapshotAvailableMode]? = nil, fetchedAt: String? = nil, label: String? = nil, description: String? = nil, iconSvg: String? = nil, docsUrl: String? = nil, defaultModeId: String? = nil, launchWrap: Bool? = nil, shownModels: [String]? = nil, models: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntryModel]? = nil) {
        self.provider = provider
        self.status = status
        self.enabled = enabled
        self.source = source
        self.error = error
        self.modes = modes
        self.fetchedAt = fetchedAt
        self.label = label
        self.description = description
        self.iconSvg = iconSvg
        self.docsUrl = docsUrl
        self.defaultModeId = defaultModeId
        self.launchWrap = launchWrap
        self.shownModels = shownModels
        self.models = models
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadCompactSnapshotThinkingSet: Codable, Sendable, Equatable {
    public var options: [AgentSnapshotFeatureSelectOption]
    public var defaultOptionId: String?

    public init(options: [AgentSnapshotFeatureSelectOption], defaultOptionId: String? = nil) {
        self.options = options
        self.defaultOptionId = defaultOptionId
    }
}

public struct GetProvidersSnapshotResponseMessagePayloadCompactSnapshot: Codable, Sendable, Equatable {
    public var entries: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntry]
    public var thinkingSets: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotThinkingSet]

    public init(entries: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntry], thinkingSets: [GetProvidersSnapshotResponseMessagePayloadCompactSnapshotThinkingSet]) {
        self.entries = entries
        self.thinkingSets = thinkingSets
    }
}

public struct GetProvidersSnapshotResponseMessagePayload: Codable, Sendable, Equatable {
    public var cwd: String?
    public var entries: [GetProvidersSnapshotResponseMessagePayloadEntry]
    public var compactSnapshot: GetProvidersSnapshotResponseMessagePayloadCompactSnapshot?
    public var snapshotHash: String?
    public var fetchedAt: [String: String]?
    public var notModified: Bool?
    public var generatedAt: String
    public var requestId: String

    public init(cwd: String? = nil, entries: [GetProvidersSnapshotResponseMessagePayloadEntry], compactSnapshot: GetProvidersSnapshotResponseMessagePayloadCompactSnapshot? = nil, snapshotHash: String? = nil, fetchedAt: [String: String]? = nil, notModified: Bool? = nil, generatedAt: String, requestId: String) {
        self.cwd = cwd
        self.entries = entries
        self.compactSnapshot = compactSnapshot
        self.snapshotHash = snapshotHash
        self.fetchedAt = fetchedAt
        self.notModified = notModified
        self.generatedAt = generatedAt
        self.requestId = requestId
    }
}

public struct GetProvidersSnapshotResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "get_providers_snapshot_response"
    public var payload: GetProvidersSnapshotResponseMessagePayload

    public init(payload: GetProvidersSnapshotResponseMessagePayload) {
        self.payload = payload
    }
}

public struct FetchRecentProviderSessionsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_recent_provider_sessions_request"
    public var requestId: String
    public var cwd: String?
    public var providers: [String]?
    public var since: String?
    public var limit: Int?
    public var query: String?

    public init(requestId: String, cwd: String? = nil, providers: [String]? = nil, since: String? = nil, limit: Int? = nil, query: String? = nil) {
        self.requestId = requestId
        self.cwd = cwd
        self.providers = providers
        self.since = since
        self.limit = limit
        self.query = query
    }
}

public struct FetchRecentProviderSessionsResponseMessagePayloadEntry: Codable, Sendable, Equatable {
    public var providerId: String
    public var providerLabel: String
    public var providerHandleId: String
    public var cwd: String
    public var title: String?
    public var firstPromptPreview: String?
    public var lastPromptPreview: String?
    public var lastActivityAt: String

    public init(providerId: String, providerLabel: String, providerHandleId: String, cwd: String, title: String? = nil, firstPromptPreview: String? = nil, lastPromptPreview: String? = nil, lastActivityAt: String) {
        self.providerId = providerId
        self.providerLabel = providerLabel
        self.providerHandleId = providerHandleId
        self.cwd = cwd
        self.title = title
        self.firstPromptPreview = firstPromptPreview
        self.lastPromptPreview = lastPromptPreview
        self.lastActivityAt = lastActivityAt
    }
}

public struct FetchRecentProviderSessionsResponseMessagePayloadProviderError: Codable, Sendable, Equatable {
    public var provider: String
    public var message: String

    public init(provider: String, message: String) {
        self.provider = provider
        self.message = message
    }
}

public struct FetchRecentProviderSessionsResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var entries: [FetchRecentProviderSessionsResponseMessagePayloadEntry]
    public var filteredAlreadyImportedCount: Int?
    public var providerErrors: [FetchRecentProviderSessionsResponseMessagePayloadProviderError]?

    public init(requestId: String, entries: [FetchRecentProviderSessionsResponseMessagePayloadEntry], filteredAlreadyImportedCount: Int? = nil, providerErrors: [FetchRecentProviderSessionsResponseMessagePayloadProviderError]? = nil) {
        self.requestId = requestId
        self.entries = entries
        self.filteredAlreadyImportedCount = filteredAlreadyImportedCount
        self.providerErrors = providerErrors
    }
}

public struct FetchRecentProviderSessionsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_recent_provider_sessions_response"
    public var payload: FetchRecentProviderSessionsResponseMessagePayload

    public init(payload: FetchRecentProviderSessionsResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceCreateRequestAgentAttachmentForgeChangeRequest: Codable, Sendable, Equatable {
    public var type: String = "forge_change_request"
    public var mimeType: String = "application/paseo-forge-change-request"
    public var forge: String?
    public var number: Int
    public var title: String
    public var url: String
    public var body: String?
    public var projectPath: String?
    public var baseRefName: String?
    public var headRefName: String?

    public init(forge: String? = nil, number: Int, title: String, url: String, body: String? = nil, projectPath: String? = nil, baseRefName: String? = nil, headRefName: String? = nil) {
        self.forge = forge
        self.number = number
        self.title = title
        self.url = url
        self.body = body
        self.projectPath = projectPath
        self.baseRefName = baseRefName
        self.headRefName = headRefName
    }
}

public struct WorkspaceCreateRequestAgentAttachmentForgeIssue: Codable, Sendable, Equatable {
    public var type: String = "forge_issue"
    public var mimeType: String = "application/paseo-forge-issue"
    public var forge: String?
    public var number: Int
    public var title: String
    public var url: String
    public var body: String?
    public var projectPath: String?

    public init(forge: String? = nil, number: Int, title: String, url: String, body: String? = nil, projectPath: String? = nil) {
        self.forge = forge
        self.number = number
        self.title = title
        self.url = url
        self.body = body
        self.projectPath = projectPath
    }
}

public struct WorkspaceCreateRequestAgentAttachmentGithubPr: Codable, Sendable, Equatable {
    public var type: String = "github_pr"
    public var mimeType: String = "application/github-pr"
    public var number: Int
    public var title: String
    public var url: String
    public var body: String?
    public var baseRefName: String?
    public var headRefName: String?

    public init(number: Int, title: String, url: String, body: String? = nil, baseRefName: String? = nil, headRefName: String? = nil) {
        self.number = number
        self.title = title
        self.url = url
        self.body = body
        self.baseRefName = baseRefName
        self.headRefName = headRefName
    }
}

public struct WorkspaceCreateRequestAgentAttachmentGithubIssue: Codable, Sendable, Equatable {
    public var type: String = "github_issue"
    public var mimeType: String = "application/github-issue"
    public var number: Int
    public var title: String
    public var url: String
    public var body: String?

    public init(number: Int, title: String, url: String, body: String? = nil) {
        self.number = number
        self.title = title
        self.url = url
        self.body = body
    }
}

public struct WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine: Codable, Sendable, Equatable {
    public var oldLineNumber: Int?
    public var newLineNumber: Int?
    public var type: String
    public var content: String

    public init(oldLineNumber: Int? = nil, newLineNumber: Int? = nil, type: String, content: String) {
        self.oldLineNumber = oldLineNumber
        self.newLineNumber = newLineNumber
        self.type = type
        self.content = content
    }
}

public struct WorkspaceCreateRequestAgentAttachmentReviewCommentContext: Codable, Sendable, Equatable {
    public var hunkHeader: String
    public var targetLine: WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine
    public var lines: [WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine]

    public init(hunkHeader: String, targetLine: WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine, lines: [WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine]) {
        self.hunkHeader = hunkHeader
        self.targetLine = targetLine
        self.lines = lines
    }
}

public struct WorkspaceCreateRequestAgentAttachmentReviewComment: Codable, Sendable, Equatable {
    public var filePath: String
    public var side: String
    public var lineNumber: Int
    public var body: String
    public var context: WorkspaceCreateRequestAgentAttachmentReviewCommentContext

    public init(filePath: String, side: String, lineNumber: Int, body: String, context: WorkspaceCreateRequestAgentAttachmentReviewCommentContext) {
        self.filePath = filePath
        self.side = side
        self.lineNumber = lineNumber
        self.body = body
        self.context = context
    }
}

public struct WorkspaceCreateRequestAgentAttachmentReview: Codable, Sendable, Equatable {
    public var type: String = "review"
    public var mimeType: String = "application/paseo-review"
    public var cwd: String
    public var mode: String
    public var baseRef: String?
    public var comments: [WorkspaceCreateRequestAgentAttachmentReviewComment]

    public init(cwd: String, mode: String, baseRef: String? = nil, comments: [WorkspaceCreateRequestAgentAttachmentReviewComment]) {
        self.cwd = cwd
        self.mode = mode
        self.baseRef = baseRef
        self.comments = comments
    }
}

public struct WorkspaceCreateRequestAgentAttachmentUploadedFile: Codable, Sendable, Equatable {
    public var type: String = "uploaded_file"
    public var id: String
    public var fileName: String
    public var mimeType: String
    public var size: Int
    public var path: String
    public var role: String = "image"

    public init(id: String, fileName: String, mimeType: String, size: Int, path: String) {
        self.id = id
        self.fileName = fileName
        self.mimeType = mimeType
        self.size = size
        self.path = path
    }
}

public enum WorkspaceCreateRequestAgentAttachment: Codable, Sendable, Equatable {
    case forgeChangeRequest(WorkspaceCreateRequestAgentAttachmentForgeChangeRequest)
    case forgeIssue(WorkspaceCreateRequestAgentAttachmentForgeIssue)
    case githubPr(WorkspaceCreateRequestAgentAttachmentGithubPr)
    case githubIssue(WorkspaceCreateRequestAgentAttachmentGithubIssue)
    case text(AgentForkContextResponseMessagePayloadAttachment)
    case review(WorkspaceCreateRequestAgentAttachmentReview)
    case uploadedFile(WorkspaceCreateRequestAgentAttachmentUploadedFile)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "forge_change_request":
            if let v = try? WorkspaceCreateRequestAgentAttachmentForgeChangeRequest(from: decoder) { self = .forgeChangeRequest(v) } else { self = .unrecognized(raw) }
        case "forge_issue":
            if let v = try? WorkspaceCreateRequestAgentAttachmentForgeIssue(from: decoder) { self = .forgeIssue(v) } else { self = .unrecognized(raw) }
        case "github_pr":
            if let v = try? WorkspaceCreateRequestAgentAttachmentGithubPr(from: decoder) { self = .githubPr(v) } else { self = .unrecognized(raw) }
        case "github_issue":
            if let v = try? WorkspaceCreateRequestAgentAttachmentGithubIssue(from: decoder) { self = .githubIssue(v) } else { self = .unrecognized(raw) }
        case "text":
            if let v = try? AgentForkContextResponseMessagePayloadAttachment(from: decoder) { self = .text(v) } else { self = .unrecognized(raw) }
        case "review":
            if let v = try? WorkspaceCreateRequestAgentAttachmentReview(from: decoder) { self = .review(v) } else { self = .unrecognized(raw) }
        case "uploaded_file":
            if let v = try? WorkspaceCreateRequestAgentAttachmentUploadedFile(from: decoder) { self = .uploadedFile(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .forgeChangeRequest(let v): try v.encode(to: encoder)
        case .forgeIssue(let v): try v.encode(to: encoder)
        case .githubPr(let v): try v.encode(to: encoder)
        case .githubIssue(let v): try v.encode(to: encoder)
        case .text(let v): try v.encode(to: encoder)
        case .review(let v): try v.encode(to: encoder)
        case .uploadedFile(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WorkspaceCreateRequestAgent: Codable, Sendable, Equatable {
    public var config: CreateAgentRequestMessageConfig
    public var env: [String: String]?
    public var callerAgentId: String?
    public var initialPrompt: String?
    public var clientMessageId: String?
    public var outputSchema: [String: JSONValue]?
    public var images: [CreateAgentRequestMessageImage]?
    public var attachments: [WorkspaceCreateRequestAgentAttachment]?
    public var autoArchive: Bool?
    public var `internal`: Bool?
    public var background: Bool?
    public var labels: [String: String]?
    public var metadata: [String: JSONValue]?
    public var agentId: String?

    public init(config: CreateAgentRequestMessageConfig, env: [String: String]? = nil, callerAgentId: String? = nil, initialPrompt: String? = nil, clientMessageId: String? = nil, outputSchema: [String: JSONValue]? = nil, images: [CreateAgentRequestMessageImage]? = nil, attachments: [WorkspaceCreateRequestAgentAttachment]? = nil, autoArchive: Bool? = nil, `internal`: Bool? = nil, background: Bool? = nil, labels: [String: String]? = nil, metadata: [String: JSONValue]? = nil, agentId: String? = nil) {
        self.config = config
        self.env = env
        self.callerAgentId = callerAgentId
        self.initialPrompt = initialPrompt
        self.clientMessageId = clientMessageId
        self.outputSchema = outputSchema
        self.images = images
        self.attachments = attachments
        self.autoArchive = autoArchive
        self.`internal` = `internal`
        self.background = background
        self.labels = labels
        self.metadata = metadata
        self.agentId = agentId
    }
}

public struct WorkspaceCreateRequestFirstAgentContext: Codable, Sendable, Equatable {
    public var prompt: String?
    public var attachments: JSONValue?

    public init(prompt: String? = nil, attachments: JSONValue? = nil) {
        self.prompt = prompt
        self.attachments = attachments
    }
}

public struct WorkspaceCreateRequestSourceDirectory: Codable, Sendable, Equatable {
    public var kind: String = "directory"
    public var path: String
    public var projectId: String?

    public init(path: String, projectId: String? = nil) {
        self.path = path
        self.projectId = projectId
    }
}

public struct WorkspaceCreateRequestSourceManagedDirectory: Codable, Sendable, Equatable {
    public var kind: String = "managed_directory"

    public init() {
    }
}

public struct WorkspaceCreateRequestSourceWorktree: Codable, Sendable, Equatable {
    public var kind: String = "worktree"
    public var cwd: String?
    public var projectId: String?
    public var action: String?
    public var refName: String?
    public var baseBranch: String?
    public var branchName: String?
    public var checkoutSource: CreateAgentRequestMessageGitCheckoutSource?
    public var githubPrNumber: Int?
    public var worktreeSlug: String?

    public init(cwd: String? = nil, projectId: String? = nil, action: String? = nil, refName: String? = nil, baseBranch: String? = nil, branchName: String? = nil, checkoutSource: CreateAgentRequestMessageGitCheckoutSource? = nil, githubPrNumber: Int? = nil, worktreeSlug: String? = nil) {
        self.cwd = cwd
        self.projectId = projectId
        self.action = action
        self.refName = refName
        self.baseBranch = baseBranch
        self.branchName = branchName
        self.checkoutSource = checkoutSource
        self.githubPrNumber = githubPrNumber
        self.worktreeSlug = worktreeSlug
    }
}

public enum WorkspaceCreateRequestSource: Codable, Sendable, Equatable {
    case directory(WorkspaceCreateRequestSourceDirectory)
    case managedDirectory(WorkspaceCreateRequestSourceManagedDirectory)
    case worktree(WorkspaceCreateRequestSourceWorktree)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "directory":
            if let v = try? WorkspaceCreateRequestSourceDirectory(from: decoder) { self = .directory(v) } else { self = .unrecognized(raw) }
        case "managed_directory":
            if let v = try? WorkspaceCreateRequestSourceManagedDirectory(from: decoder) { self = .managedDirectory(v) } else { self = .unrecognized(raw) }
        case "worktree":
            if let v = try? WorkspaceCreateRequestSourceWorktree(from: decoder) { self = .worktree(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .directory(let v): try v.encode(to: encoder)
        case .managedDirectory(let v): try v.encode(to: encoder)
        case .worktree(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WorkspaceCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.create.request"
    public var workspaceId: String?
    public var agent: WorkspaceCreateRequestAgent?
    public var subscribe: Bool?
    public var requestId: String
    public var idempotencyKey: String?
    public var title: String?
    public var metadata: [String: JSONValue]?
    public var firstAgentContext: WorkspaceCreateRequestFirstAgentContext?
    public var `internal`: Bool?
    public var background: Bool?
    public var callerAgentId: String?
    public var source: WorkspaceCreateRequestSource

    public init(workspaceId: String? = nil, agent: WorkspaceCreateRequestAgent? = nil, subscribe: Bool? = nil, requestId: String, idempotencyKey: String? = nil, title: String? = nil, metadata: [String: JSONValue]? = nil, firstAgentContext: WorkspaceCreateRequestFirstAgentContext? = nil, `internal`: Bool? = nil, background: Bool? = nil, callerAgentId: String? = nil, source: WorkspaceCreateRequestSource) {
        self.workspaceId = workspaceId
        self.agent = agent
        self.subscribe = subscribe
        self.requestId = requestId
        self.idempotencyKey = idempotencyKey
        self.title = title
        self.metadata = metadata
        self.firstAgentContext = firstAgentContext
        self.`internal` = `internal`
        self.background = background
        self.callerAgentId = callerAgentId
        self.source = source
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceDiffStat: Codable, Sendable, Equatable {
    public var additions: Double
    public var deletions: Double

    public init(additions: Double, deletions: Double) {
        self.additions = additions
        self.deletions = deletions
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceScriptTunnel: Codable, Sendable, Equatable {
    public var exposureId: String
    public var providerId: String
    public var state: String
    public var url: String?
    public var stability: String?
    public var detail: String?
    public var error: String?

    public init(exposureId: String, providerId: String, state: String, url: String? = nil, stability: String? = nil, detail: String? = nil, error: String? = nil) {
        self.exposureId = exposureId
        self.providerId = providerId
        self.state = state
        self.url = url
        self.stability = stability
        self.detail = detail
        self.error = error
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceScript: Codable, Sendable, Equatable {
    public var scriptName: String
    public var type: String?
    public var hostname: String
    public var port: Int?
    public var localProxyUrl: String?
    public var publicProxyUrl: String?
    public var proxyUrl: String?
    public var tunnel: WorkspaceCreateResponsePayloadCreationWorkspaceScriptTunnel?
    public var lifecycle: String
    public var health: String?
    public var exitCode: Double?
    public var terminalId: String?

    public init(scriptName: String, type: String? = nil, hostname: String, port: Int? = nil, localProxyUrl: String? = nil, publicProxyUrl: String? = nil, proxyUrl: String? = nil, tunnel: WorkspaceCreateResponsePayloadCreationWorkspaceScriptTunnel? = nil, lifecycle: String, health: String? = nil, exitCode: Double? = nil, terminalId: String? = nil) {
        self.scriptName = scriptName
        self.type = type
        self.hostname = hostname
        self.port = port
        self.localProxyUrl = localProxyUrl
        self.publicProxyUrl = publicProxyUrl
        self.proxyUrl = proxyUrl
        self.tunnel = tunnel
        self.lifecycle = lifecycle
        self.health = health
        self.exitCode = exitCode
        self.terminalId = terminalId
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntimeAheadBehind: Codable, Sendable, Equatable {
    public var ahead: Double
    public var behind: Double

    public init(ahead: Double, behind: Double) {
        self.ahead = ahead
        self.behind = behind
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntime: Codable, Sendable, Equatable {
    public var currentBranch: String?
    public var remoteUrl: String?
    public var isPaseoOwnedWorktree: Bool?
    public var isDirty: Bool?
    public var aheadBehind: WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntimeAheadBehind?
    public var aheadOfOrigin: Double?
    public var behindOfOrigin: Double?

    public init(currentBranch: String? = nil, remoteUrl: String? = nil, isPaseoOwnedWorktree: Bool? = nil, isDirty: Bool? = nil, aheadBehind: WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntimeAheadBehind? = nil, aheadOfOrigin: Double? = nil, behindOfOrigin: Double? = nil) {
        self.currentBranch = currentBranch
        self.remoteUrl = remoteUrl
        self.isPaseoOwnedWorktree = isPaseoOwnedWorktree
        self.isDirty = isDirty
        self.aheadBehind = aheadBehind
        self.aheadOfOrigin = aheadOfOrigin
        self.behindOfOrigin = behindOfOrigin
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequestCheck: Codable, Sendable, Equatable {
    public var name: String
    public var status: String
    public var url: String?
    public var workflow: String?
    public var duration: String?
    public var traits: [String]?

    public init(name: String, status: String, url: String? = nil, workflow: String? = nil, duration: String? = nil, traits: [String]? = nil) {
        self.name = name
        self.status = status
        self.url = url
        self.workflow = workflow
        self.duration = duration
        self.traits = traits
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequest: Codable, Sendable, Equatable {
    public var number: Double?
    public var url: String
    public var title: String
    public var state: String
    public var baseRefName: String
    public var headRefName: String
    public var isMerged: Bool
    public var isDraft: Bool?
    public var mergeable: String?
    public var checks: [WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequestCheck]?
    public var checksStatus: String?
    public var reviewDecision: String?
    public var repoOwner: String?
    public var repoName: String?
    public var github: JSONValue?

    public init(number: Double? = nil, url: String, title: String, state: String, baseRefName: String, headRefName: String, isMerged: Bool, isDraft: Bool? = nil, mergeable: String? = nil, checks: [WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequestCheck]? = nil, checksStatus: String? = nil, reviewDecision: String? = nil, repoOwner: String? = nil, repoName: String? = nil, github: JSONValue? = nil) {
        self.number = number
        self.url = url
        self.title = title
        self.state = state
        self.baseRefName = baseRefName
        self.headRefName = headRefName
        self.isMerged = isMerged
        self.isDraft = isDraft
        self.mergeable = mergeable
        self.checks = checks
        self.checksStatus = checksStatus
        self.reviewDecision = reviewDecision
        self.repoOwner = repoOwner
        self.repoName = repoName
        self.github = github
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimeError: Codable, Sendable, Equatable {
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntime: Codable, Sendable, Equatable {
    public var featuresEnabled: Bool?
    public var pullRequest: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequest?
    public var error: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimeError?
    public var refreshedAt: String?

    public init(featuresEnabled: Bool? = nil, pullRequest: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimePullRequest? = nil, error: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntimeError? = nil, refreshedAt: String? = nil) {
        self.featuresEnabled = featuresEnabled
        self.pullRequest = pullRequest
        self.error = error
        self.refreshedAt = refreshedAt
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspaceForgeWeb: Codable, Sendable, Equatable {
    public var host: String
    public var referenceRepository: String?

    public init(host: String, referenceRepository: String? = nil) {
        self.host = host
        self.referenceRepository = referenceRepository
    }
}

public struct WorkspaceCreateResponsePayloadCreationWorkspace: Codable, Sendable, Equatable {
    public var parentWorkspaceId: String?
    public var id: String
    public var projectId: String?
    public var projectDisplayName: String?
    public var projectCustomName: String?
    public var projectCustomIconRevision: String?
    public var projectRootPath: String?
    public var workspaceDirectory: String?
    public var setupStatus: String?
    public var worktreeSlug: String?
    public var projectKind: String?
    public var workspaceKind: String
    public var name: String
    public var title: String?
    public var branch: String?
    public var baseBranch: String?
    public var pinnedAt: String?
    public var labels: [String]?
    public var metadata: [String: JSONValue]?
    public var `internal`: Bool?
    public var background: Bool?
    public var archivingAt: String?
    public var status: String
    public var waitingOn: Int?
    public var heartbeatCount: Int?
    public var statusEnteredAt: String?
    public var activityAt: String?
    public var createdAt: String?
    public var updatedAt: String?
    public var lastUserMessageAt: String?
    public var diffStat: WorkspaceCreateResponsePayloadCreationWorkspaceDiffStat?
    public var scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]?
    public var gitRuntime: WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntime?
    public var githubRuntime: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntime?
    public var forge: String?
    public var forgeWeb: WorkspaceCreateResponsePayloadCreationWorkspaceForgeWeb?
    public var project: AgentEntryProject?
    public var syncSeq: Int?

    public init(parentWorkspaceId: String? = nil, id: String, projectId: String? = nil, projectDisplayName: String? = nil, projectCustomName: String? = nil, projectCustomIconRevision: String? = nil, projectRootPath: String? = nil, workspaceDirectory: String? = nil, setupStatus: String? = nil, worktreeSlug: String? = nil, projectKind: String? = nil, workspaceKind: String, name: String, title: String? = nil, branch: String? = nil, baseBranch: String? = nil, pinnedAt: String? = nil, labels: [String]? = nil, metadata: [String: JSONValue]? = nil, `internal`: Bool? = nil, background: Bool? = nil, archivingAt: String? = nil, status: String, waitingOn: Int? = nil, heartbeatCount: Int? = nil, statusEnteredAt: String? = nil, activityAt: String? = nil, createdAt: String? = nil, updatedAt: String? = nil, lastUserMessageAt: String? = nil, diffStat: WorkspaceCreateResponsePayloadCreationWorkspaceDiffStat? = nil, scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]? = nil, gitRuntime: WorkspaceCreateResponsePayloadCreationWorkspaceGitRuntime? = nil, githubRuntime: WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntime? = nil, forge: String? = nil, forgeWeb: WorkspaceCreateResponsePayloadCreationWorkspaceForgeWeb? = nil, project: AgentEntryProject? = nil, syncSeq: Int? = nil) {
        self.parentWorkspaceId = parentWorkspaceId
        self.id = id
        self.projectId = projectId
        self.projectDisplayName = projectDisplayName
        self.projectCustomName = projectCustomName
        self.projectCustomIconRevision = projectCustomIconRevision
        self.projectRootPath = projectRootPath
        self.workspaceDirectory = workspaceDirectory
        self.setupStatus = setupStatus
        self.worktreeSlug = worktreeSlug
        self.projectKind = projectKind
        self.workspaceKind = workspaceKind
        self.name = name
        self.title = title
        self.branch = branch
        self.baseBranch = baseBranch
        self.pinnedAt = pinnedAt
        self.labels = labels
        self.metadata = metadata
        self.`internal` = `internal`
        self.background = background
        self.archivingAt = archivingAt
        self.status = status
        self.waitingOn = waitingOn
        self.heartbeatCount = heartbeatCount
        self.statusEnteredAt = statusEnteredAt
        self.activityAt = activityAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUserMessageAt = lastUserMessageAt
        self.diffStat = diffStat
        self.scripts = scripts
        self.gitRuntime = gitRuntime
        self.githubRuntime = githubRuntime
        self.forge = forge
        self.forgeWeb = forgeWeb
        self.project = project
        self.syncSeq = syncSeq
    }
}

public struct WorkspaceCreateResponsePayloadCreation: Codable, Sendable, Equatable {
    public var kind: String
    public var idempotencyKey: String
    public var revision: Int
    public var phase: String
    public var workspaceId: String?
    public var agentId: String?
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace?
    public var agent: AgentSnapshot?
    public var error: String?
    public var setupSkippedReason: String?
    public var errorCode: String?
    public var failedStage: String?
    public var outcomeUnknown: Bool?

    public init(kind: String, idempotencyKey: String, revision: Int, phase: String, workspaceId: String? = nil, agentId: String? = nil, workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, agent: AgentSnapshot? = nil, error: String? = nil, setupSkippedReason: String? = nil, errorCode: String? = nil, failedStage: String? = nil, outcomeUnknown: Bool? = nil) {
        self.kind = kind
        self.idempotencyKey = idempotencyKey
        self.revision = revision
        self.phase = phase
        self.workspaceId = workspaceId
        self.agentId = agentId
        self.workspace = workspace
        self.agent = agent
        self.error = error
        self.setupSkippedReason = setupSkippedReason
        self.errorCode = errorCode
        self.failedStage = failedStage
        self.outcomeUnknown = outcomeUnknown
    }
}

public struct WorkspaceCreateResponsePayload: Codable, Sendable, Equatable {
    public var agent: AgentSnapshot?
    public var creation: WorkspaceCreateResponsePayloadCreation?
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace?
    public var setupTerminalId: String?
    public var setupSkippedReason: String?
    public var error: String?
    public var errorCode: String?
    public var requestId: String

    public init(agent: AgentSnapshot? = nil, creation: WorkspaceCreateResponsePayloadCreation? = nil, workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, setupTerminalId: String? = nil, setupSkippedReason: String? = nil, error: String? = nil, errorCode: String? = nil, requestId: String) {
        self.agent = agent
        self.creation = creation
        self.workspace = workspace
        self.setupTerminalId = setupTerminalId
        self.setupSkippedReason = setupSkippedReason
        self.error = error
        self.errorCode = errorCode
        self.requestId = requestId
    }
}

public struct WorkspaceCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.create.response"
    public var payload: WorkspaceCreateResponsePayload

    public init(payload: WorkspaceCreateResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonGetPairingOfferRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.get_pairing_offer.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct DaemonGetPairingOfferResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var url: String
    public var qr: String?
    public var relayEnabled: Bool

    public init(requestId: String, url: String, qr: String? = nil, relayEnabled: Bool) {
        self.requestId = requestId
        self.url = url
        self.qr = qr
        self.relayEnabled = relayEnabled
    }
}

public struct DaemonGetPairingOfferResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.get_pairing_offer.response"
    public var payload: DaemonGetPairingOfferResponsePayload

    public init(payload: DaemonGetPairingOfferResponsePayload) {
        self.payload = payload
    }
}

public struct ListTerminalsRequest: Codable, Sendable, Equatable {
    public var type: String = "list_terminals_request"
    public var cwd: String?
    public var workspaceId: String?
    public var requestId: String

    public init(cwd: String? = nil, workspaceId: String? = nil, requestId: String) {
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct ListTerminalsResponsePayloadTerminalActivity: Codable, Sendable, Equatable {
    public var state: String?
    public var attentionReason: String?
    public var changedAt: Double

    public init(state: String? = nil, attentionReason: String? = nil, changedAt: Double) {
        self.state = state
        self.attentionReason = attentionReason
        self.changedAt = changedAt
    }
}

public struct ListTerminalsResponsePayloadTerminal: Codable, Sendable, Equatable {
    public var createdAt: String?
    public var isScript: Bool?
    public var id: String
    public var name: String
    public var cwd: String?
    public var workspaceId: String?
    public var title: String?
    public var activity: ListTerminalsResponsePayloadTerminalActivity?

    public init(createdAt: String? = nil, isScript: Bool? = nil, id: String, name: String, cwd: String? = nil, workspaceId: String? = nil, title: String? = nil, activity: ListTerminalsResponsePayloadTerminalActivity? = nil) {
        self.createdAt = createdAt
        self.isScript = isScript
        self.id = id
        self.name = name
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.title = title
        self.activity = activity
    }
}

public struct ListTerminalsResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String?
    public var terminals: [ListTerminalsResponsePayloadTerminal]
    public var requestId: String

    public init(cwd: String? = nil, terminals: [ListTerminalsResponsePayloadTerminal], requestId: String) {
        self.cwd = cwd
        self.terminals = terminals
        self.requestId = requestId
    }
}

public struct ListTerminalsResponse: Codable, Sendable, Equatable {
    public var type: String = "list_terminals_response"
    public var payload: ListTerminalsResponsePayload

    public init(payload: ListTerminalsResponsePayload) {
        self.payload = payload
    }
}

public struct CreateTerminalRequestDefaultColors: Codable, Sendable, Equatable {
    public var foreground: String
    public var background: String
    public var cursor: String?

    public init(foreground: String, background: String, cursor: String? = nil) {
        self.foreground = foreground
        self.background = background
        self.cursor = cursor
    }
}

public struct CreateTerminalRequestSize: Codable, Sendable, Equatable {
    public var rows: Int
    public var cols: Int

    public init(rows: Int, cols: Int) {
        self.rows = rows
        self.cols = cols
    }
}

public struct CreateTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "create_terminal_request"
    public var cwd: String
    public var workspaceId: String?
    public var name: String?
    public var agentId: String?
    public var command: String?
    public var args: [String]?
    public var defaultColors: CreateTerminalRequestDefaultColors?
    public var size: CreateTerminalRequestSize?
    public var requestId: String

    public init(cwd: String, workspaceId: String? = nil, name: String? = nil, agentId: String? = nil, command: String? = nil, args: [String]? = nil, defaultColors: CreateTerminalRequestDefaultColors? = nil, size: CreateTerminalRequestSize? = nil, requestId: String) {
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.name = name
        self.agentId = agentId
        self.command = command
        self.args = args
        self.defaultColors = defaultColors
        self.size = size
        self.requestId = requestId
    }
}

public struct CreateTerminalResponsePayloadTerminal: Codable, Sendable, Equatable {
    public var createdAt: String?
    public var isScript: Bool?
    public var id: String
    public var name: String
    public var cwd: String
    public var workspaceId: String?
    public var title: String?
    public var activity: ListTerminalsResponsePayloadTerminalActivity?

    public init(createdAt: String? = nil, isScript: Bool? = nil, id: String, name: String, cwd: String, workspaceId: String? = nil, title: String? = nil, activity: ListTerminalsResponsePayloadTerminalActivity? = nil) {
        self.createdAt = createdAt
        self.isScript = isScript
        self.id = id
        self.name = name
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.title = title
        self.activity = activity
    }
}

public struct CreateTerminalResponsePayload: Codable, Sendable, Equatable {
    public var terminal: CreateTerminalResponsePayloadTerminal?
    public var error: String?
    public var requestId: String

    public init(terminal: CreateTerminalResponsePayloadTerminal? = nil, error: String? = nil, requestId: String) {
        self.terminal = terminal
        self.error = error
        self.requestId = requestId
    }
}

public struct CreateTerminalResponse: Codable, Sendable, Equatable {
    public var type: String = "create_terminal_response"
    public var payload: CreateTerminalResponsePayload

    public init(payload: CreateTerminalResponsePayload) {
        self.payload = payload
    }
}

public struct SubscribeTerminalRequestRestore: Codable, Sendable, Equatable {
    public var mode: String
    public var scrollbackLines: Int?
    public var size: CreateTerminalRequestSize?

    public init(mode: String, scrollbackLines: Int? = nil, size: CreateTerminalRequestSize? = nil) {
        self.mode = mode
        self.scrollbackLines = scrollbackLines
        self.size = size
    }
}

public struct SubscribeTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "subscribe_terminal_request"
    public var terminalId: String
    public var requestId: String
    public var restore: SubscribeTerminalRequestRestore?

    public init(terminalId: String, requestId: String, restore: SubscribeTerminalRequestRestore? = nil) {
        self.terminalId = terminalId
        self.requestId = requestId
        self.restore = restore
    }
}

public struct SubscribeTerminalResponse: Codable, Sendable, Equatable {
    public var type: String = "subscribe_terminal_response"
    public var payload: JSONValue

    public init(payload: JSONValue) {
        self.payload = payload
    }
}

public struct UnsubscribeTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "unsubscribe_terminal_request"
    public var terminalId: String

    public init(terminalId: String) {
        self.terminalId = terminalId
    }
}

public struct TerminalInputMessageInput: Codable, Sendable, Equatable {
    public var type: String = "input"
    public var data: String

    public init(data: String) {
        self.data = data
    }
}

public struct TerminalInputMessageResize: Codable, Sendable, Equatable {
    public var type: String = "resize"
    public var rows: Double
    public var cols: Double
    public var intent: String?

    public init(rows: Double, cols: Double, intent: String? = nil) {
        self.rows = rows
        self.cols = cols
        self.intent = intent
    }
}

public struct TerminalInputMessageMouse: Codable, Sendable, Equatable {
    public var type: String = "mouse"
    public var row: Double
    public var col: Double
    public var button: Double
    public var action: String

    public init(row: Double, col: Double, button: Double, action: String) {
        self.row = row
        self.col = col
        self.button = button
        self.action = action
    }
}

public struct TerminalInputMessagePalette: Codable, Sendable, Equatable {
    public var type: String = "palette"
    public var defaultColors: CreateTerminalRequestDefaultColors
    public var intent: String?

    public init(defaultColors: CreateTerminalRequestDefaultColors, intent: String? = nil) {
        self.defaultColors = defaultColors
        self.intent = intent
    }
}

public enum TerminalInputMessage: Codable, Sendable, Equatable {
    case input(TerminalInputMessageInput)
    case resize(TerminalInputMessageResize)
    case mouse(TerminalInputMessageMouse)
    case palette(TerminalInputMessagePalette)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "input":
            if let v = try? TerminalInputMessageInput(from: decoder) { self = .input(v) } else { self = .unrecognized(raw) }
        case "resize":
            if let v = try? TerminalInputMessageResize(from: decoder) { self = .resize(v) } else { self = .unrecognized(raw) }
        case "mouse":
            if let v = try? TerminalInputMessageMouse(from: decoder) { self = .mouse(v) } else { self = .unrecognized(raw) }
        case "palette":
            if let v = try? TerminalInputMessagePalette(from: decoder) { self = .palette(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .input(let v): try v.encode(to: encoder)
        case .resize(let v): try v.encode(to: encoder)
        case .mouse(let v): try v.encode(to: encoder)
        case .palette(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct TerminalInput: Codable, Sendable, Equatable {
    public var type: String = "terminal_input"
    public var terminalId: String
    public var message: TerminalInputMessage

    public init(terminalId: String, message: TerminalInputMessage) {
        self.terminalId = terminalId
        self.message = message
    }
}

public struct CaptureTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "capture_terminal_request"
    public var terminalId: String
    public var start: Int?
    public var end: Int?
    public var stripAnsi: Bool?
    public var requestId: String

    public init(terminalId: String, start: Int? = nil, end: Int? = nil, stripAnsi: Bool? = nil, requestId: String) {
        self.terminalId = terminalId
        self.start = start
        self.end = end
        self.stripAnsi = stripAnsi
        self.requestId = requestId
    }
}

public struct CaptureTerminalResponsePayload: Codable, Sendable, Equatable {
    public var terminalId: String
    public var lines: [String]
    public var totalLines: Int
    public var requestId: String

    public init(terminalId: String, lines: [String], totalLines: Int, requestId: String) {
        self.terminalId = terminalId
        self.lines = lines
        self.totalLines = totalLines
        self.requestId = requestId
    }
}

public struct CaptureTerminalResponse: Codable, Sendable, Equatable {
    public var type: String = "capture_terminal_response"
    public var payload: CaptureTerminalResponsePayload

    public init(payload: CaptureTerminalResponsePayload) {
        self.payload = payload
    }
}

public struct KillTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "kill_terminal_request"
    public var terminalId: String
    public var requestId: String

    public init(terminalId: String, requestId: String) {
        self.terminalId = terminalId
        self.requestId = requestId
    }
}

public struct KillTerminalResponsePayload: Codable, Sendable, Equatable {
    public var terminalId: String
    public var success: Bool
    public var requestId: String

    public init(terminalId: String, success: Bool, requestId: String) {
        self.terminalId = terminalId
        self.success = success
        self.requestId = requestId
    }
}

public struct KillTerminalResponse: Codable, Sendable, Equatable {
    public var type: String = "kill_terminal_response"
    public var payload: KillTerminalResponsePayload

    public init(payload: KillTerminalResponsePayload) {
        self.payload = payload
    }
}

public struct FileExplorerRequest: Codable, Sendable, Equatable {
    public var type: String = "file_explorer_request"
    public var cwd: String
    public var path: String?
    public var mode: String
    public var requestId: String
    public var acceptBinary: Bool?
    public var maxBytes: Int?
    public var ifRevision: String?

    public init(cwd: String, path: String? = nil, mode: String, requestId: String, acceptBinary: Bool? = nil, maxBytes: Int? = nil, ifRevision: String? = nil) {
        self.cwd = cwd
        self.path = path
        self.mode = mode
        self.requestId = requestId
        self.acceptBinary = acceptBinary
        self.maxBytes = maxBytes
        self.ifRevision = ifRevision
    }
}

public struct FileExplorerResponsePayloadDirectoryEntry: Codable, Sendable, Equatable {
    public var name: String
    public var path: String
    public var kind: String
    public var size: Double
    public var modifiedAt: String

    public init(name: String, path: String, kind: String, size: Double, modifiedAt: String) {
        self.name = name
        self.path = path
        self.kind = kind
        self.size = size
        self.modifiedAt = modifiedAt
    }
}

public struct FileExplorerResponsePayloadDirectory: Codable, Sendable, Equatable {
    public var path: String
    public var entries: [FileExplorerResponsePayloadDirectoryEntry]

    public init(path: String, entries: [FileExplorerResponsePayloadDirectoryEntry]) {
        self.path = path
        self.entries = entries
    }
}

public struct FileExplorerResponsePayloadFile: Codable, Sendable, Equatable {
    public var path: String
    public var kind: String
    public var encoding: String
    public var content: String?
    public var mimeType: String?
    public var size: Double
    public var modifiedAt: String
    public var revision: String?

    public init(path: String, kind: String, encoding: String, content: String? = nil, mimeType: String? = nil, size: Double, modifiedAt: String, revision: String? = nil) {
        self.path = path
        self.kind = kind
        self.encoding = encoding
        self.content = content
        self.mimeType = mimeType
        self.size = size
        self.modifiedAt = modifiedAt
        self.revision = revision
    }
}

public struct FileExplorerResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var path: String
    public var mode: String
    public var directory: FileExplorerResponsePayloadDirectory?
    public var file: FileExplorerResponsePayloadFile?
    public var error: String?
    public var requestId: String
    public var notModified: Bool?
    public var revision: String?
    public var modifiedAt: String?
    public var size: Double?
    public var mimeType: String?
    public var kind: String?

    public init(cwd: String, path: String, mode: String, directory: FileExplorerResponsePayloadDirectory? = nil, file: FileExplorerResponsePayloadFile? = nil, error: String? = nil, requestId: String, notModified: Bool? = nil, revision: String? = nil, modifiedAt: String? = nil, size: Double? = nil, mimeType: String? = nil, kind: String? = nil) {
        self.cwd = cwd
        self.path = path
        self.mode = mode
        self.directory = directory
        self.file = file
        self.error = error
        self.requestId = requestId
        self.notModified = notModified
        self.revision = revision
        self.modifiedAt = modifiedAt
        self.size = size
        self.mimeType = mimeType
        self.kind = kind
    }
}

public struct FileExplorerResponse: Codable, Sendable, Equatable {
    public var type: String = "file_explorer_response"
    public var payload: FileExplorerResponsePayload

    public init(payload: FileExplorerResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutDiffGetRequestCompare: Codable, Sendable, Equatable {
    public var mode: String
    public var baseRef: String?
    public var ignoreWhitespace: Bool?

    public init(mode: String, baseRef: String? = nil, ignoreWhitespace: Bool? = nil) {
        self.mode = mode
        self.baseRef = baseRef
        self.ignoreWhitespace = ignoreWhitespace
    }
}

public struct CheckoutDiffGetRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.diff.get.request"
    public var cwd: String
    public var compare: CheckoutDiffGetRequestCompare
    public var requestId: String

    public init(cwd: String, compare: CheckoutDiffGetRequestCompare, requestId: String) {
        self.cwd = cwd
        self.compare = compare
        self.requestId = requestId
    }
}

public struct CheckoutDiffGetResponsePayloadFileHunkLineToken: Codable, Sendable, Equatable {
    public var text: String
    public var style: String?

    public init(text: String, style: String? = nil) {
        self.text = text
        self.style = style
    }
}

public struct CheckoutDiffGetResponsePayloadFileHunkLine: Codable, Sendable, Equatable {
    public var type: String
    public var content: String
    public var tokens: [CheckoutDiffGetResponsePayloadFileHunkLineToken]?

    public init(type: String, content: String, tokens: [CheckoutDiffGetResponsePayloadFileHunkLineToken]? = nil) {
        self.type = type
        self.content = content
        self.tokens = tokens
    }
}

public struct CheckoutDiffGetResponsePayloadFileHunk: Codable, Sendable, Equatable {
    public var oldStart: Double
    public var oldCount: Double
    public var newStart: Double
    public var newCount: Double
    public var lines: [CheckoutDiffGetResponsePayloadFileHunkLine]

    public init(oldStart: Double, oldCount: Double, newStart: Double, newCount: Double, lines: [CheckoutDiffGetResponsePayloadFileHunkLine]) {
        self.oldStart = oldStart
        self.oldCount = oldCount
        self.newStart = newStart
        self.newCount = newCount
        self.lines = lines
    }
}

public struct CheckoutDiffGetResponsePayloadFile: Codable, Sendable, Equatable {
    public var path: String
    public var oldPath: String?
    public var isNew: Bool
    public var isDeleted: Bool
    public var additions: Double
    public var deletions: Double
    public var hunks: [CheckoutDiffGetResponsePayloadFileHunk]
    public var status: String?

    public init(path: String, oldPath: String? = nil, isNew: Bool, isDeleted: Bool, additions: Double, deletions: Double, hunks: [CheckoutDiffGetResponsePayloadFileHunk], status: String? = nil) {
        self.path = path
        self.oldPath = oldPath
        self.isNew = isNew
        self.isDeleted = isDeleted
        self.additions = additions
        self.deletions = deletions
        self.hunks = hunks
        self.status = status
    }
}

public struct CheckoutDiffGetResponsePayloadError: Codable, Sendable, Equatable {
    public var code: String
    public var message: String

    public init(code: String, message: String) {
        self.code = code
        self.message = message
    }
}

public struct CheckoutDiffGetResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var files: [CheckoutDiffGetResponsePayloadFile]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var diffTooLarge: Bool?
    public var requestId: String

    public init(cwd: String, files: [CheckoutDiffGetResponsePayloadFile], error: CheckoutDiffGetResponsePayloadError? = nil, diffTooLarge: Bool? = nil, requestId: String) {
        self.cwd = cwd
        self.files = files
        self.error = error
        self.diffTooLarge = diffTooLarge
        self.requestId = requestId
    }
}

public struct CheckoutDiffGetResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.diff.get.response"
    public var payload: CheckoutDiffGetResponsePayload

    public init(payload: CheckoutDiffGetResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutCommitRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_commit_request"
    public var cwd: String
    public var message: String?
    public var addAll: Bool?
    public var requestId: String

    public init(cwd: String, message: String? = nil, addAll: Bool? = nil, requestId: String) {
        self.cwd = cwd
        self.message = message
        self.addAll = addAll
        self.requestId = requestId
    }
}

public struct CheckoutCommitResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var success: Bool
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, success: Bool, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutCommitResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_commit_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutPushRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_push_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutPushResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_push_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutPrCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_create_request"
    public var cwd: String
    public var title: String?
    public var body: String?
    public var baseRef: String?
    public var requestId: String

    public init(cwd: String, title: String? = nil, body: String? = nil, baseRef: String? = nil, requestId: String) {
        self.cwd = cwd
        self.title = title
        self.body = body
        self.baseRef = baseRef
        self.requestId = requestId
    }
}

public struct CheckoutPrCreateResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var url: String?
    public var number: Double?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, url: String? = nil, number: Double? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.url = url
        self.number = number
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutPrCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_create_response"
    public var payload: CheckoutPrCreateResponsePayload

    public init(payload: CheckoutPrCreateResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_status_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_status_response"
    public var payload: JSONValue

    public init(payload: JSONValue) {
        self.payload = payload
    }
}

public struct CheckoutMergeRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_merge_request"
    public var cwd: String
    public var baseRef: String?
    public var strategy: String?
    public var requireCleanTarget: Bool?
    public var requestId: String

    public init(cwd: String, baseRef: String? = nil, strategy: String? = nil, requireCleanTarget: Bool? = nil, requestId: String) {
        self.cwd = cwd
        self.baseRef = baseRef
        self.strategy = strategy
        self.requireCleanTarget = requireCleanTarget
        self.requestId = requestId
    }
}

public struct CheckoutMergeResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_merge_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct PaseoWorktreeArchiveRequest: Codable, Sendable, Equatable {
    public var type: String = "paseo_worktree_archive_request"
    public var worktreePath: String?
    public var repoRoot: String?
    public var branchName: String?
    public var workspaceId: String?
    public var scope: String?
    public var force: Bool?
    public var deleteWorktreeFromDisk: Bool?
    public var requestId: String

    public init(worktreePath: String? = nil, repoRoot: String? = nil, branchName: String? = nil, workspaceId: String? = nil, scope: String? = nil, force: Bool? = nil, deleteWorktreeFromDisk: Bool? = nil, requestId: String) {
        self.worktreePath = worktreePath
        self.repoRoot = repoRoot
        self.branchName = branchName
        self.workspaceId = workspaceId
        self.scope = scope
        self.force = force
        self.deleteWorktreeFromDisk = deleteWorktreeFromDisk
        self.requestId = requestId
    }
}

public struct PaseoWorktreeArchiveResponsePayloadDirectoryLeftBehind: Codable, Sendable, Equatable {
    public var path: String
    public var reason: String

    public init(path: String, reason: String) {
        self.path = path
        self.reason = reason
    }
}

public struct PaseoWorktreeArchiveResponsePayloadWarningPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct PaseoWorktreeArchiveResponsePayloadWarning: Codable, Sendable, Equatable {
    public var message: String
    public var code: String?
    public var params: [String: JSONValue]?
    public var plugin: PaseoWorktreeArchiveResponsePayloadWarningPlugin?

    public init(message: String, code: String? = nil, params: [String: JSONValue]? = nil, plugin: PaseoWorktreeArchiveResponsePayloadWarningPlugin? = nil) {
        self.message = message
        self.code = code
        self.params = params
        self.plugin = plugin
    }
}

public struct PaseoWorktreeArchiveResponsePayload: Codable, Sendable, Equatable {
    public var success: Bool
    public var removedAgents: [String]?
    public var removedDirectory: Bool?
    public var directoryLeftBehind: PaseoWorktreeArchiveResponsePayloadDirectoryLeftBehind?
    public var warnings: [PaseoWorktreeArchiveResponsePayloadWarning]?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(success: Bool, removedAgents: [String]? = nil, removedDirectory: Bool? = nil, directoryLeftBehind: PaseoWorktreeArchiveResponsePayloadDirectoryLeftBehind? = nil, warnings: [PaseoWorktreeArchiveResponsePayloadWarning]? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.success = success
        self.removedAgents = removedAgents
        self.removedDirectory = removedDirectory
        self.directoryLeftBehind = directoryLeftBehind
        self.warnings = warnings
        self.error = error
        self.requestId = requestId
    }
}

public struct PaseoWorktreeArchiveResponse: Codable, Sendable, Equatable {
    public var type: String = "paseo_worktree_archive_response"
    public var payload: PaseoWorktreeArchiveResponsePayload

    public init(payload: PaseoWorktreeArchiveResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutDeleteBranchRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.delete_branch.request"
    public var cwd: String
    public var branch: String
    public var mergedInto: String?
    public var requestId: String

    public init(cwd: String, branch: String, mergedInto: String? = nil, requestId: String) {
        self.cwd = cwd
        self.branch = branch
        self.mergedInto = mergedInto
        self.requestId = requestId
    }
}

public struct CheckoutDeleteBranchResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var success: Bool
    public var cwd: String
    public var branch: String
    public var error: CheckoutDiffGetResponsePayloadError?

    public init(requestId: String, success: Bool, cwd: String, branch: String, error: CheckoutDiffGetResponsePayloadError? = nil) {
        self.requestId = requestId
        self.success = success
        self.cwd = cwd
        self.branch = branch
        self.error = error
    }
}

public struct CheckoutDeleteBranchResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.delete_branch.response"
    public var payload: CheckoutDeleteBranchResponsePayload

    public init(payload: CheckoutDeleteBranchResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutRefreshRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.refresh.request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutRefreshResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.refresh.response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct AgentRewindRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.rewind.request"
    public var agentId: String
    public var messageId: String
    public var mode: String
    public var requestId: String

    public init(agentId: String, messageId: String, mode: String, requestId: String) {
        self.agentId = agentId
        self.messageId = messageId
        self.mode = mode
        self.requestId = requestId
    }
}

public struct AgentRewindResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var ok: Bool
    public var error: String?

    public init(requestId: String, agentId: String, ok: Bool, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.ok = ok
        self.error = error
    }
}

public struct AgentRewindResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.rewind.response"
    public var payload: AgentRewindResponseMessagePayload

    public init(payload: AgentRewindResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentTimelineSearchRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.search.request"
    public var agentId: String
    public var requestId: String
    public var query: String
    public var cursor: Int?

    public init(agentId: String, requestId: String, query: String, cursor: Int? = nil) {
        self.agentId = agentId
        self.requestId = requestId
        self.query = query
        self.cursor = cursor
    }
}

public struct AgentTimelineSearchResponseMessagePayloadLocation: Codable, Sendable, Equatable {
    public var seq: Int
    public var role: String
    public var count: Int?

    public init(seq: Int, role: String, count: Int? = nil) {
        self.seq = seq
        self.role = role
        self.count = count
    }
}

public struct AgentTimelineSearchResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var epoch: String
    public var locations: [AgentTimelineSearchResponseMessagePayloadLocation]
    public var nextCursor: Int?
    public var error: String?

    public init(requestId: String, agentId: String, epoch: String, locations: [AgentTimelineSearchResponseMessagePayloadLocation], nextCursor: Int? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.epoch = epoch
        self.locations = locations
        self.nextCursor = nextCursor
        self.error = error
    }
}

public struct AgentTimelineSearchResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.search.response"
    public var payload: AgentTimelineSearchResponseMessagePayload

    public init(payload: AgentTimelineSearchResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ListProviderModelsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_models_request"
    public var provider: String
    public var cwd: String?
    public var requestId: String

    public init(provider: String, cwd: String? = nil, requestId: String) {
        self.provider = provider
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct ListProviderModelsResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var models: [GetProvidersSnapshotResponseMessagePayloadEntryModel]?
    public var error: String?
    public var fetchedAt: String
    public var requestId: String

    public init(provider: String, models: [GetProvidersSnapshotResponseMessagePayloadEntryModel]? = nil, error: String? = nil, fetchedAt: String, requestId: String) {
        self.provider = provider
        self.models = models
        self.error = error
        self.fetchedAt = fetchedAt
        self.requestId = requestId
    }
}

public struct ListProviderModelsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_models_response"
    public var payload: ListProviderModelsResponseMessagePayload

    public init(payload: ListProviderModelsResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ListProviderModesRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_modes_request"
    public var provider: String
    public var cwd: String?
    public var requestId: String

    public init(provider: String, cwd: String? = nil, requestId: String) {
        self.provider = provider
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct ListProviderModesResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var modes: [AgentSnapshotAvailableMode]?
    public var error: String?
    public var fetchedAt: String
    public var requestId: String

    public init(provider: String, modes: [AgentSnapshotAvailableMode]? = nil, error: String? = nil, fetchedAt: String, requestId: String) {
        self.provider = provider
        self.modes = modes
        self.error = error
        self.fetchedAt = fetchedAt
        self.requestId = requestId
    }
}

public struct ListProviderModesResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_modes_response"
    public var payload: ListProviderModesResponseMessagePayload

    public init(payload: ListProviderModesResponseMessagePayload) {
        self.payload = payload
    }
}

public struct CheckoutPullRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_pull_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutPullResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_pull_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutSwitchBranchRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_switch_branch_request"
    public var cwd: String
    public var branch: String
    public var requestId: String

    public init(cwd: String, branch: String, requestId: String) {
        self.cwd = cwd
        self.branch = branch
        self.requestId = requestId
    }
}

public struct CheckoutSwitchBranchResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var success: Bool
    public var branch: String
    public var source: String?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, success: Bool, branch: String, source: String? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.success = success
        self.branch = branch
        self.source = source
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutSwitchBranchResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_switch_branch_response"
    public var payload: CheckoutSwitchBranchResponsePayload

    public init(payload: CheckoutSwitchBranchResponsePayload) {
        self.payload = payload
    }
}

public struct BranchSuggestionsRequest: Codable, Sendable, Equatable {
    public var type: String = "branch_suggestions_request"
    public var cwd: String
    public var query: String?
    public var limit: Int?
    public var refMode: String = "exact"
    public var requestId: String

    public init(cwd: String, query: String? = nil, limit: Int? = nil, requestId: String) {
        self.cwd = cwd
        self.query = query
        self.limit = limit
        self.requestId = requestId
    }
}

public struct BranchSuggestionsResponsePayloadBranchDetail: Codable, Sendable, Equatable {
    public var name: String
    public var committerDate: Double
    public var hasLocal: Bool?
    public var hasRemote: Bool?
    public var localAhead: Int?
    public var localBehind: Int?

    public init(name: String, committerDate: Double, hasLocal: Bool? = nil, hasRemote: Bool? = nil, localAhead: Int? = nil, localBehind: Int? = nil) {
        self.name = name
        self.committerDate = committerDate
        self.hasLocal = hasLocal
        self.hasRemote = hasRemote
        self.localAhead = localAhead
        self.localBehind = localBehind
    }
}

public struct BranchSuggestionsResponsePayload: Codable, Sendable, Equatable {
    public var branches: [String]
    public var branchDetails: [BranchSuggestionsResponsePayloadBranchDetail]?
    public var error: String?
    public var requestId: String

    public init(branches: [String], branchDetails: [BranchSuggestionsResponsePayloadBranchDetail]? = nil, error: String? = nil, requestId: String) {
        self.branches = branches
        self.branchDetails = branchDetails
        self.error = error
        self.requestId = requestId
    }
}

public struct BranchSuggestionsResponse: Codable, Sendable, Equatable {
    public var type: String = "branch_suggestions_response"
    public var payload: BranchSuggestionsResponsePayload

    public init(payload: BranchSuggestionsResponsePayload) {
        self.payload = payload
    }
}

public struct FileUploadRequest: Codable, Sendable, Equatable {
    public var type: String = "file.upload.request"
    public var fileName: String
    public var mimeType: String
    public var size: Int
    public var modifiedAt: String
    public var requestId: String

    public init(fileName: String, mimeType: String, size: Int, modifiedAt: String, requestId: String) {
        self.fileName = fileName
        self.mimeType = mimeType
        self.size = size
        self.modifiedAt = modifiedAt
        self.requestId = requestId
    }
}

public struct FileUploadResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var file: WorkspaceCreateRequestAgentAttachmentUploadedFile?
    public var error: String?

    public init(requestId: String, file: WorkspaceCreateRequestAgentAttachmentUploadedFile? = nil, error: String? = nil) {
        self.requestId = requestId
        self.file = file
        self.error = error
    }
}

public struct FileUploadResponse: Codable, Sendable, Equatable {
    public var type: String = "file.upload.response"
    public var payload: FileUploadResponsePayload

    public init(payload: FileUploadResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleCreateRequestCadenceEvery: Codable, Sendable, Equatable {
    public var type: String = "every"
    public var everyMs: Int

    public init(everyMs: Int) {
        self.everyMs = everyMs
    }
}

public struct ScheduleCreateRequestCadenceCron: Codable, Sendable, Equatable {
    public var type: String = "cron"
    public var expression: String
    public var timezone: String?

    public init(expression: String, timezone: String? = nil) {
        self.expression = expression
        self.timezone = timezone
    }
}

public enum ScheduleCreateRequestCadence: Codable, Sendable, Equatable {
    case every(ScheduleCreateRequestCadenceEvery)
    case cron(ScheduleCreateRequestCadenceCron)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "every":
            if let v = try? ScheduleCreateRequestCadenceEvery(from: decoder) { self = .every(v) } else { self = .unrecognized(raw) }
        case "cron":
            if let v = try? ScheduleCreateRequestCadenceCron(from: decoder) { self = .cron(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .every(let v): try v.encode(to: encoder)
        case .cron(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ScheduleCreateRequestTargetSelf: Codable, Sendable, Equatable {
    public var type: String = "self"
    public var agentId: String

    public init(agentId: String) {
        self.agentId = agentId
    }
}

public struct ScheduleCreateRequestTargetAgent: Codable, Sendable, Equatable {
    public var type: String = "agent"
    public var agentId: String

    public init(agentId: String) {
        self.agentId = agentId
    }
}

public struct ScheduleCreateRequestTargetNewAgentConfig: Codable, Sendable, Equatable {
    public var provider: String
    public var cwd: String
    public var modeId: String?
    public var model: String?
    public var thinkingOptionId: String?
    public var archiveOnFinish: Bool?
    public var isolation: String?
    public var title: String?
    public var providerOptions: [String: JSONValue]?
    public var featureValues: [String: JSONValue]?
    public var systemPrompt: String?
    public var mcpServers: [String: JSONValue]?

    public init(provider: String, cwd: String, modeId: String? = nil, model: String? = nil, thinkingOptionId: String? = nil, archiveOnFinish: Bool? = nil, isolation: String? = nil, title: String? = nil, providerOptions: [String: JSONValue]? = nil, featureValues: [String: JSONValue]? = nil, systemPrompt: String? = nil, mcpServers: [String: JSONValue]? = nil) {
        self.provider = provider
        self.cwd = cwd
        self.modeId = modeId
        self.model = model
        self.thinkingOptionId = thinkingOptionId
        self.archiveOnFinish = archiveOnFinish
        self.isolation = isolation
        self.title = title
        self.providerOptions = providerOptions
        self.featureValues = featureValues
        self.systemPrompt = systemPrompt
        self.mcpServers = mcpServers
    }
}

public struct ScheduleCreateRequestTargetNewAgent: Codable, Sendable, Equatable {
    public var type: String = "new-agent"
    public var config: ScheduleCreateRequestTargetNewAgentConfig

    public init(config: ScheduleCreateRequestTargetNewAgentConfig) {
        self.config = config
    }
}

public enum ScheduleCreateRequestTarget: Codable, Sendable, Equatable {
    case `self`(ScheduleCreateRequestTargetSelf)
    case agent(ScheduleCreateRequestTargetAgent)
    case newAgent(ScheduleCreateRequestTargetNewAgent)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "self":
            if let v = try? ScheduleCreateRequestTargetSelf(from: decoder) { self = .`self`(v) } else { self = .unrecognized(raw) }
        case "agent":
            if let v = try? ScheduleCreateRequestTargetAgent(from: decoder) { self = .agent(v) } else { self = .unrecognized(raw) }
        case "new-agent":
            if let v = try? ScheduleCreateRequestTargetNewAgent(from: decoder) { self = .newAgent(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .`self`(let v): try v.encode(to: encoder)
        case .agent(let v): try v.encode(to: encoder)
        case .newAgent(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ScheduleCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/create"
    public var requestId: String
    public var prompt: String
    public var name: String?
    public var cadence: ScheduleCreateRequestCadence
    public var target: ScheduleCreateRequestTarget
    public var maxRuns: Int?
    public var expiresAt: String?
    public var runOnCreate: Bool?

    public init(requestId: String, prompt: String, name: String? = nil, cadence: ScheduleCreateRequestCadence, target: ScheduleCreateRequestTarget, maxRuns: Int? = nil, expiresAt: String? = nil, runOnCreate: Bool? = nil) {
        self.requestId = requestId
        self.prompt = prompt
        self.name = name
        self.cadence = cadence
        self.target = target
        self.maxRuns = maxRuns
        self.expiresAt = expiresAt
        self.runOnCreate = runOnCreate
    }
}

public enum ScheduleCreateResponsePayloadScheduleTarget: Codable, Sendable, Equatable {
    case agent(ScheduleCreateRequestTargetAgent)
    case newAgent(ScheduleCreateRequestTargetNewAgent)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "agent":
            if let v = try? ScheduleCreateRequestTargetAgent(from: decoder) { self = .agent(v) } else { self = .unrecognized(raw) }
        case "new-agent":
            if let v = try? ScheduleCreateRequestTargetNewAgent(from: decoder) { self = .newAgent(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .agent(let v): try v.encode(to: encoder)
        case .newAgent(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ScheduleCreateResponsePayloadSchedule: Codable, Sendable, Equatable {
    public var id: String
    public var name: String?
    public var prompt: String
    public var cadence: ScheduleCreateRequestCadence
    public var target: ScheduleCreateResponsePayloadScheduleTarget
    public var status: String
    public var createdAt: String
    public var updatedAt: String
    public var nextRunAt: String?
    public var lastRunAt: String?
    public var pausedAt: String?
    public var expiresAt: String?
    public var maxRuns: Int?

    public init(id: String, name: String? = nil, prompt: String, cadence: ScheduleCreateRequestCadence, target: ScheduleCreateResponsePayloadScheduleTarget, status: String, createdAt: String, updatedAt: String, nextRunAt: String? = nil, lastRunAt: String? = nil, pausedAt: String? = nil, expiresAt: String? = nil, maxRuns: Int? = nil) {
        self.id = id
        self.name = name
        self.prompt = prompt
        self.cadence = cadence
        self.target = target
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.nextRunAt = nextRunAt
        self.lastRunAt = lastRunAt
        self.pausedAt = pausedAt
        self.expiresAt = expiresAt
        self.maxRuns = maxRuns
    }
}

public struct ScheduleCreateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var schedule: ScheduleCreateResponsePayloadSchedule?
    public var error: String?

    public init(requestId: String, schedule: ScheduleCreateResponsePayloadSchedule? = nil, error: String? = nil) {
        self.requestId = requestId
        self.schedule = schedule
        self.error = error
    }
}

public struct ScheduleCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/create/response"
    public var payload: ScheduleCreateResponsePayload

    public init(payload: ScheduleCreateResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleListRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/list"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct ScheduleListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var schedules: [ScheduleCreateResponsePayloadSchedule]
    public var error: String?

    public init(requestId: String, schedules: [ScheduleCreateResponsePayloadSchedule], error: String? = nil) {
        self.requestId = requestId
        self.schedules = schedules
        self.error = error
    }
}

public struct ScheduleListResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/list/response"
    public var payload: ScheduleListResponsePayload

    public init(payload: ScheduleListResponsePayload) {
        self.payload = payload
    }
}

public struct SchedulePauseRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/pause"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct SchedulePauseResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/pause/response"
    public var payload: ScheduleCreateResponsePayload

    public init(payload: ScheduleCreateResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleResumeRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/resume"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct ScheduleResumeResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/resume/response"
    public var payload: ScheduleCreateResponsePayload

    public init(payload: ScheduleCreateResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleDeleteRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/delete"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct ScheduleDeleteResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var scheduleId: String
    public var error: String?

    public init(requestId: String, scheduleId: String, error: String? = nil) {
        self.requestId = requestId
        self.scheduleId = scheduleId
        self.error = error
    }
}

public struct ScheduleDeleteResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/delete/response"
    public var payload: ScheduleDeleteResponsePayload

    public init(payload: ScheduleDeleteResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleRunOnceRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/run-once"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct ScheduleRunOnceResponsePayloadScheduleRun: Codable, Sendable, Equatable {
    public var id: String
    public var scheduledFor: String
    public var startedAt: String
    public var endedAt: String?
    public var status: String
    public var agentId: String?
    public var workspaceId: String?
    public var output: String?
    public var error: String?

    public init(id: String, scheduledFor: String, startedAt: String, endedAt: String? = nil, status: String, agentId: String? = nil, workspaceId: String? = nil, output: String? = nil, error: String? = nil) {
        self.id = id
        self.scheduledFor = scheduledFor
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.status = status
        self.agentId = agentId
        self.workspaceId = workspaceId
        self.output = output
        self.error = error
    }
}

public struct ScheduleRunOnceResponsePayloadSchedule: Codable, Sendable, Equatable {
    public var id: String
    public var name: String?
    public var prompt: String
    public var cadence: ScheduleCreateRequestCadence
    public var target: ScheduleCreateResponsePayloadScheduleTarget
    public var status: String
    public var createdAt: String
    public var updatedAt: String
    public var nextRunAt: String?
    public var lastRunAt: String?
    public var pausedAt: String?
    public var expiresAt: String?
    public var maxRuns: Int?
    public var runs: [ScheduleRunOnceResponsePayloadScheduleRun]

    public init(id: String, name: String? = nil, prompt: String, cadence: ScheduleCreateRequestCadence, target: ScheduleCreateResponsePayloadScheduleTarget, status: String, createdAt: String, updatedAt: String, nextRunAt: String? = nil, lastRunAt: String? = nil, pausedAt: String? = nil, expiresAt: String? = nil, maxRuns: Int? = nil, runs: [ScheduleRunOnceResponsePayloadScheduleRun]) {
        self.id = id
        self.name = name
        self.prompt = prompt
        self.cadence = cadence
        self.target = target
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.nextRunAt = nextRunAt
        self.lastRunAt = lastRunAt
        self.pausedAt = pausedAt
        self.expiresAt = expiresAt
        self.maxRuns = maxRuns
        self.runs = runs
    }
}

public struct ScheduleRunOnceResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var schedule: ScheduleRunOnceResponsePayloadSchedule?
    public var error: String?

    public init(requestId: String, schedule: ScheduleRunOnceResponsePayloadSchedule? = nil, error: String? = nil) {
        self.requestId = requestId
        self.schedule = schedule
        self.error = error
    }
}

public struct ScheduleRunOnceResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/run-once/response"
    public var payload: ScheduleRunOnceResponsePayload

    public init(payload: ScheduleRunOnceResponsePayload) {
        self.payload = payload
    }
}

public struct DirectorySuggestionsRequest: Codable, Sendable, Equatable {
    public var type: String = "directory_suggestions_request"
    public var query: String
    public var cwd: String?
    public var includeFiles: Bool?
    public var includeDirectories: Bool?
    public var matchMode: String?
    public var limit: Int?
    public var requestId: String

    public init(query: String, cwd: String? = nil, includeFiles: Bool? = nil, includeDirectories: Bool? = nil, matchMode: String? = nil, limit: Int? = nil, requestId: String) {
        self.query = query
        self.cwd = cwd
        self.includeFiles = includeFiles
        self.includeDirectories = includeDirectories
        self.matchMode = matchMode
        self.limit = limit
        self.requestId = requestId
    }
}

public struct DirectorySuggestionsResponsePayloadEntry: Codable, Sendable, Equatable {
    public var path: String
    public var kind: String

    public init(path: String, kind: String) {
        self.path = path
        self.kind = kind
    }
}

public struct DirectorySuggestionsResponsePayload: Codable, Sendable, Equatable {
    public var directories: [String]
    public var entries: [DirectorySuggestionsResponsePayloadEntry]?
    public var error: String?
    public var requestId: String

    public init(directories: [String], entries: [DirectorySuggestionsResponsePayloadEntry]? = nil, error: String? = nil, requestId: String) {
        self.directories = directories
        self.entries = entries
        self.error = error
        self.requestId = requestId
    }
}

public struct DirectorySuggestionsResponse: Codable, Sendable, Equatable {
    public var type: String = "directory_suggestions_response"
    public var payload: DirectorySuggestionsResponsePayload

    public init(payload: DirectorySuggestionsResponsePayload) {
        self.payload = payload
    }
}

