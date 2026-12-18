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

public struct AbortRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "abort_request"

    public init() {
    }
}

public struct ActivityLogMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var id: String
    public var timestamp: JSONValue
    public var type: String
    public var content: String
    public var metadata: [String: JSONValue]?

    public init(subscriptionId: String? = nil, id: String, timestamp: JSONValue, type: String, content: String, metadata: [String: JSONValue]? = nil) {
        self.subscriptionId = subscriptionId
        self.id = id
        self.timestamp = timestamp
        self.type = type
        self.content = content
        self.metadata = metadata
    }
}

public struct ActivityLogMessage: Codable, Sendable, Equatable {
    public var type: String = "activity_log"
    public var payload: ActivityLogMessagePayload

    public init(payload: ActivityLogMessagePayload) {
        self.payload = payload
    }
}

public struct AgentArchivedMessagePayload: Codable, Sendable, Equatable {
    public var agentId: String
    public var archivedAt: String
    public var requestId: String

    public init(agentId: String, archivedAt: String, requestId: String) {
        self.agentId = agentId
        self.archivedAt = archivedAt
        self.requestId = requestId
    }
}

public struct AgentArchivedMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_archived"
    public var payload: AgentArchivedMessagePayload

    public init(payload: AgentArchivedMessagePayload) {
        self.payload = payload
    }
}

public struct AgentAttentionRequiredMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var reason: String
    public var timestamp: String
    public var shouldNotify: Bool
    public var notification: StreamEventAttentionRequiredNotification?

    public init(subscriptionId: String? = nil, agentId: String, reason: String, timestamp: String, shouldNotify: Bool, notification: StreamEventAttentionRequiredNotification? = nil) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.reason = reason
        self.timestamp = timestamp
        self.shouldNotify = shouldNotify
        self.notification = notification
    }
}

public struct AgentAttentionRequiredMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_attention_required"
    public var payload: AgentAttentionRequiredMessagePayload

    public init(payload: AgentAttentionRequiredMessagePayload) {
        self.payload = payload
    }
}

public struct AgentBackgroundWorkItem: Codable, Sendable, Equatable {
    public var id: String
    public var kind: String
    public var description: String?
    public var command: String?
    public var startedAt: String
    public var canStop: Bool?
    public var stopToken: String?

    public init(id: String, kind: String, description: String? = nil, command: String? = nil, startedAt: String, canStop: Bool? = nil, stopToken: String? = nil) {
        self.id = id
        self.kind = kind
        self.description = description
        self.command = command
        self.startedAt = startedAt
        self.canStop = canStop
        self.stopToken = stopToken
    }
}

public struct AgentBackgroundWorkListRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.background_work.list.request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentBackgroundWorkListResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var items: [AgentBackgroundWorkItem]
    public var error: String?

    public init(requestId: String, agentId: String, items: [AgentBackgroundWorkItem], error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.items = items
        self.error = error
    }
}

public struct AgentBackgroundWorkListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.background_work.list.response"
    public var payload: AgentBackgroundWorkListResponseMessagePayload

    public init(payload: AgentBackgroundWorkListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentBackgroundWorkStopRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.background_work.stop.request"
    public var agentId: String
    public var itemId: String
    public var stopToken: String
    public var requestId: String

    public init(agentId: String, itemId: String, stopToken: String, requestId: String) {
        self.agentId = agentId
        self.itemId = itemId
        self.stopToken = stopToken
        self.requestId = requestId
    }
}

public struct AgentBackgroundWorkStopResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var itemId: String
    public var error: String?

    public init(requestId: String, agentId: String, itemId: String, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.itemId = itemId
        self.error = error
    }
}

public struct AgentBackgroundWorkStopResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.background_work.stop.response"
    public var payload: AgentBackgroundWorkStopResponseMessagePayload

    public init(payload: AgentBackgroundWorkStopResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentBackgroundWorkUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var items: [AgentBackgroundWorkItem]

    public init(subscriptionId: String? = nil, agentId: String, items: [AgentBackgroundWorkItem]) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.items = items
    }
}

public struct AgentBackgroundWorkUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.background_work.update"
    public var payload: AgentBackgroundWorkUpdateMessagePayload

    public init(payload: AgentBackgroundWorkUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct AgentConfigApplyRequestMessageConfig: Codable, Sendable, Equatable {
    public var modelId: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var options: [String: JSONValue]?

    public init(modelId: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, options: [String: JSONValue]? = nil) {
        self.modelId = modelId
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.featureValues = featureValues
        self.options = options
    }
}

public struct AgentConfigApplyRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.config.apply.request"
    public var agentId: String
    public var config: AgentConfigApplyRequestMessageConfig
    public var expectedProvider: String?
    public var requestId: String

    public init(agentId: String, config: AgentConfigApplyRequestMessageConfig, expectedProvider: String? = nil, requestId: String) {
        self.agentId = agentId
        self.config = config
        self.expectedProvider = expectedProvider
        self.requestId = requestId
    }
}

public struct AgentConfigApplyResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.config.apply.response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.create.request"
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
    public var attachments: [WorkspaceCreateRequestAgentAttachment]?
    public var git: CreateAgentRequestMessageGit?
    public var worktree: CreateAgentRequestMessageWorktree?
    public var autoArchive: Bool?
    public var `internal`: Bool?
    public var background: Bool?
    public var labels: [String: String]?
    public var metadata: [String: JSONValue]?
    public var requestId: String
    public var agentId: String?
    public var subscribe: Bool?

    public init(idempotencyKey: String? = nil, config: CreateAgentRequestMessageConfig, env: [String: String]? = nil, workspaceId: String? = nil, callerAgentId: String? = nil, worktreeName: String? = nil, initialPrompt: String? = nil, clientMessageId: String? = nil, outputSchema: [String: JSONValue]? = nil, images: [CreateAgentRequestMessageImage]? = nil, attachments: [WorkspaceCreateRequestAgentAttachment]? = nil, git: CreateAgentRequestMessageGit? = nil, worktree: CreateAgentRequestMessageWorktree? = nil, autoArchive: Bool? = nil, `internal`: Bool? = nil, background: Bool? = nil, labels: [String: String]? = nil, metadata: [String: JSONValue]? = nil, requestId: String, agentId: String? = nil, subscribe: Bool? = nil) {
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
        self.agentId = agentId
        self.subscribe = subscribe
    }
}

public struct AgentCreateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agent: AgentSnapshot?
    public var error: String?
    public var creation: WorkspaceCreateResponsePayloadCreation?

    public init(requestId: String, agent: AgentSnapshot? = nil, error: String? = nil, creation: WorkspaceCreateResponsePayloadCreation? = nil) {
        self.requestId = requestId
        self.agent = agent
        self.error = error
        self.creation = creation
    }
}

public struct AgentCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.create.response"
    public var payload: AgentCreateResponsePayload

    public init(payload: AgentCreateResponsePayload) {
        self.payload = payload
    }
}

public struct AgentCreationUpdatePayload: Codable, Sendable, Equatable {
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
    public var subscriptionId: String?

    public init(kind: String, idempotencyKey: String, revision: Int, phase: String, workspaceId: String? = nil, agentId: String? = nil, workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, agent: AgentSnapshot? = nil, error: String? = nil, setupSkippedReason: String? = nil, errorCode: String? = nil, failedStage: String? = nil, outcomeUnknown: Bool? = nil, subscriptionId: String? = nil) {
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
        self.subscriptionId = subscriptionId
    }
}

public struct AgentCreationUpdate: Codable, Sendable, Equatable {
    public var type: String = "agent.create.update"
    public var payload: AgentCreationUpdatePayload

    public init(payload: AgentCreationUpdatePayload) {
        self.payload = payload
    }
}

public struct AgentDeletedMessagePayload: Codable, Sendable, Equatable {
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentDeletedMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_deleted"
    public var payload: AgentDeletedMessagePayload

    public init(payload: AgentDeletedMessagePayload) {
        self.payload = payload
    }
}

public struct AgentDetachRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.detach.request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentDetachResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.detach.response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentListItemPayload: Codable, Sendable, Equatable {
    public var id: String
    public var shortId: String
    public var title: String?
    public var provider: String
    public var model: String?
    public var thinkingOptionId: String?
    public var effectiveThinkingOptionId: String?
    public var status: String
    public var backgroundWork: AgentSnapshotBackgroundWork?
    public var waitingOn: Int?
    public var cwd: String
    public var createdAt: String
    public var updatedAt: String
    public var lastUserMessageAt: String?
    public var archivedAt: String?
    public var requiresAttention: Bool?
    public var attentionReason: String?
    public var attentionTimestamp: String?
    public var labels: [String: String]?
    public var providerUnavailable: Bool?

    public init(id: String, shortId: String, title: String? = nil, provider: String, model: String? = nil, thinkingOptionId: String? = nil, effectiveThinkingOptionId: String? = nil, status: String, backgroundWork: AgentSnapshotBackgroundWork? = nil, waitingOn: Int? = nil, cwd: String, createdAt: String, updatedAt: String, lastUserMessageAt: String? = nil, archivedAt: String? = nil, requiresAttention: Bool? = nil, attentionReason: String? = nil, attentionTimestamp: String? = nil, labels: [String: String]? = nil, providerUnavailable: Bool? = nil) {
        self.id = id
        self.shortId = shortId
        self.title = title
        self.provider = provider
        self.model = model
        self.thinkingOptionId = thinkingOptionId
        self.effectiveThinkingOptionId = effectiveThinkingOptionId
        self.status = status
        self.backgroundWork = backgroundWork
        self.waitingOn = waitingOn
        self.cwd = cwd
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastUserMessageAt = lastUserMessageAt
        self.archivedAt = archivedAt
        self.requiresAttention = requiresAttention
        self.attentionReason = attentionReason
        self.attentionTimestamp = attentionTimestamp
        self.labels = labels
        self.providerUnavailable = providerUnavailable
    }
}

public struct AgentListMessagePayload: Codable, Sendable, Equatable {
    public var agents: [AgentSnapshot]

    public init(agents: [AgentSnapshot]) {
        self.agents = agents
    }
}

public struct AgentListMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_list"
    public var payload: AgentListMessagePayload

    public init(payload: AgentListMessagePayload) {
        self.payload = payload
    }
}

public struct AgentMetadataUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.metadata.update.request"
    public var agentId: String
    public var patch: [String: JSONValue]
    public var requestId: String

    public init(agentId: String, patch: [String: JSONValue], requestId: String) {
        self.agentId = agentId
        self.patch = patch
        self.requestId = requestId
    }
}

public struct AgentMetadataUpdateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var accepted: Bool
    public var metadata: [String: JSONValue]?
    public var error: String?

    public init(requestId: String, agentId: String, accepted: Bool, metadata: [String: JSONValue]? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.accepted = accepted
        self.metadata = metadata
        self.error = error
    }
}

public struct AgentMetadataUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.metadata.update.response"
    public var payload: AgentMetadataUpdateResponsePayload

    public init(payload: AgentMetadataUpdateResponsePayload) {
        self.payload = payload
    }
}

public struct AgentProfile: Codable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var icon: String?
    public var color: String?
    public var provider: String
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var options: [String: JSONValue]?
    public var systemPrompt: String?
    public var notes: String?

    public init(id: String, name: String, icon: String? = nil, color: String? = nil, provider: String, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, options: [String: JSONValue]? = nil, systemPrompt: String? = nil, notes: String? = nil) {
        self.id = id
        self.name = name
        self.icon = icon
        self.color = color
        self.provider = provider
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.featureValues = featureValues
        self.options = options
        self.systemPrompt = systemPrompt
        self.notes = notes
    }
}

public struct AgentProviderSwitchRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.provider.switch.request"
    public var requestId: String
    public var agentId: String
    public var provider: String
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var providerOptions: [String: JSONValue]?
    public var text: String
    public var messageId: String
    public var images: [CreateAgentRequestMessageImage]?
    public var attachments: JSONValue?
    public var activeTurnBehavior: String = "queue"

    public init(requestId: String, agentId: String, provider: String, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, providerOptions: [String: JSONValue]? = nil, text: String, messageId: String, images: [CreateAgentRequestMessageImage]? = nil, attachments: JSONValue? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.provider = provider
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.providerOptions = providerOptions
        self.text = text
        self.messageId = messageId
        self.images = images
        self.attachments = attachments
    }
}

public struct AgentProviderSwitchResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var accepted: Bool
    public var agent: AgentSnapshot?
    public var error: String?
    public var deliveryStatus: String = "queued"
    public var messageId: String?

    public init(requestId: String, agentId: String, accepted: Bool, agent: AgentSnapshot? = nil, error: String? = nil, messageId: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.accepted = accepted
        self.agent = agent
        self.error = error
        self.messageId = messageId
    }
}

public struct AgentProviderSwitchResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider.switch.response"
    public var payload: AgentProviderSwitchResponseMessagePayload

    public init(payload: AgentProviderSwitchResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentQueuePromoteRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.promote.request"
    public var agentId: String
    public var messageId: String
    public var activeTurnBehavior: String
    public var requestId: String

    public init(agentId: String, messageId: String, activeTurnBehavior: String, requestId: String) {
        self.agentId = agentId
        self.messageId = messageId
        self.activeTurnBehavior = activeTurnBehavior
        self.requestId = requestId
    }
}

public struct AgentQueuePromoteResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var messageId: String
    public var promoted: Bool
    public var dispatchedIds: [String]?
    public var reason: String?
    public var error: String?

    public init(requestId: String, agentId: String, messageId: String, promoted: Bool, dispatchedIds: [String]? = nil, reason: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.messageId = messageId
        self.promoted = promoted
        self.dispatchedIds = dispatchedIds
        self.reason = reason
        self.error = error
    }
}

public struct AgentQueuePromoteResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.promote.response"
    public var payload: AgentQueuePromoteResponseMessagePayload

    public init(payload: AgentQueuePromoteResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentQueueSyncRequestMessageArgs: Codable, Sendable, Equatable {
    public var agentId: String

    public init(agentId: String) {
        self.agentId = agentId
    }
}

public struct AgentQueueSyncRequestMessageSync: Codable, Sendable, Equatable {
    public var epoch: String
    public var afterSeq: Int

    public init(epoch: String, afterSeq: Int) {
        self.epoch = epoch
        self.afterSeq = afterSeq
    }
}

public struct AgentQueueSyncRequestMessagePage: Codable, Sendable, Equatable {
    public var direction: String
    public var cursor: Int?
    public var limit: Int?
    public var wholeTurns: Bool?

    public init(direction: String, cursor: Int? = nil, limit: Int? = nil, wholeTurns: Bool? = nil) {
        self.direction = direction
        self.cursor = cursor
        self.limit = limit
        self.wholeTurns = wholeTurns
    }
}

public struct AgentQueueSyncRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.sync.request"
    public var requestId: String
    public var args: AgentQueueSyncRequestMessageArgs
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: AgentQueueSyncRequestMessageSync?
    public var page: AgentQueueSyncRequestMessagePage?

    public init(requestId: String, args: AgentQueueSyncRequestMessageArgs, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: AgentQueueSyncRequestMessageSync? = nil, page: AgentQueueSyncRequestMessagePage? = nil) {
        self.requestId = requestId
        self.args = args
        self.subscribe = subscribe
        self.sync = sync
        self.page = page
    }
}

public struct AgentQueueSyncResponseMessagePayloadSync: Codable, Sendable, Equatable {
    public var mode: String
    public var epoch: String
    public var headSeq: Int
    public var startSeq: Int?
    public var hasOlder: Bool?
    public var hasNewer: Bool?
    public var reason: String?

    public init(mode: String, epoch: String, headSeq: Int, startSeq: Int? = nil, hasOlder: Bool? = nil, hasNewer: Bool? = nil, reason: String? = nil) {
        self.mode = mode
        self.epoch = epoch
        self.headSeq = headSeq
        self.startSeq = startSeq
        self.hasOlder = hasOlder
        self.hasNewer = hasNewer
        self.reason = reason
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderUser: Codable, Sendable, Equatable {
    public var kind: String = "user"

    public init() {
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentMessage: Codable, Sendable, Equatable {
    public var kind: String = "agent_message"
    public var agentId: String
    public var serverId: String?
    public var title: String?

    public init(agentId: String, serverId: String? = nil, title: String? = nil) {
        self.agentId = agentId
        self.serverId = serverId
        self.title = title
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentNotification: Codable, Sendable, Equatable {
    public var kind: String = "agent_notification"
    public var agentId: String
    public var serverId: String?
    public var title: String?
    public var event: String

    public init(agentId: String, serverId: String? = nil, title: String? = nil, event: String) {
        self.agentId = agentId
        self.serverId = serverId
        self.title = title
        self.event = event
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderChangeRequestUpdate: Codable, Sendable, Equatable {
    public var kind: String = "change_request_update"
    public var url: String

    public init(url: String) {
        self.url = url
    }
}

public enum AgentQueueSyncResponseMessagePayloadSnapshotItemValueSender: Codable, Sendable, Equatable {
    case user(AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderUser)
    case agentMessage(AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentMessage)
    case agentNotification(AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentNotification)
    case changeRequestUpdate(AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderChangeRequestUpdate)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "user":
            if let v = try? AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderUser(from: decoder) { self = .user(v) } else { self = .unrecognized(raw) }
        case "agent_message":
            if let v = try? AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentMessage(from: decoder) { self = .agentMessage(v) } else { self = .unrecognized(raw) }
        case "agent_notification":
            if let v = try? AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderAgentNotification(from: decoder) { self = .agentNotification(v) } else { self = .unrecognized(raw) }
        case "change_request_update":
            if let v = try? AgentQueueSyncResponseMessagePayloadSnapshotItemValueSenderChangeRequestUpdate(from: decoder) { self = .changeRequestUpdate(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .user(let v): try v.encode(to: encoder)
        case .agentMessage(let v): try v.encode(to: encoder)
        case .agentNotification(let v): try v.encode(to: encoder)
        case .changeRequestUpdate(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValueProviderSwitch: Codable, Sendable, Equatable {
    public var provider: String
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var providerOptions: [String: JSONValue]?

    public init(provider: String, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, providerOptions: [String: JSONValue]? = nil) {
        self.provider = provider
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.providerOptions = providerOptions
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItemValue: Codable, Sendable, Equatable {
    public var id: String
    public var seq: Int
    public var enqueuedAt: String
    public var text: String
    public var attachments: [WorkspaceCreateRequestAgentAttachment]?
    public var sender: AgentQueueSyncResponseMessagePayloadSnapshotItemValueSender
    public var held: Bool
    public var state: String
    public var providerSwitch: AgentQueueSyncResponseMessagePayloadSnapshotItemValueProviderSwitch?

    public init(id: String, seq: Int, enqueuedAt: String, text: String, attachments: [WorkspaceCreateRequestAgentAttachment]? = nil, sender: AgentQueueSyncResponseMessagePayloadSnapshotItemValueSender, held: Bool, state: String, providerSwitch: AgentQueueSyncResponseMessagePayloadSnapshotItemValueProviderSwitch? = nil) {
        self.id = id
        self.seq = seq
        self.enqueuedAt = enqueuedAt
        self.text = text
        self.attachments = attachments
        self.sender = sender
        self.held = held
        self.state = state
        self.providerSwitch = providerSwitch
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotItem: Codable, Sendable, Equatable {
    public var seq: Int
    public var value: AgentQueueSyncResponseMessagePayloadSnapshotItemValue

    public init(seq: Int, value: AgentQueueSyncResponseMessagePayloadSnapshotItemValue) {
        self.seq = seq
        self.value = value
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshotMeta: Codable, Sendable, Equatable {
    public var held: Bool

    public init(held: Bool) {
        self.held = held
    }
}

public struct AgentQueueSyncResponseMessagePayloadSnapshot: Codable, Sendable, Equatable {
    public var items: [AgentQueueSyncResponseMessagePayloadSnapshotItem]
    public var meta: AgentQueueSyncResponseMessagePayloadSnapshotMeta

    public init(items: [AgentQueueSyncResponseMessagePayloadSnapshotItem], meta: AgentQueueSyncResponseMessagePayloadSnapshotMeta) {
        self.items = items
        self.meta = meta
    }
}

public struct AgentQueueSyncResponseMessagePayloadDeltaRemoval: Codable, Sendable, Equatable {
    public var id: String
    public var seq: Int

    public init(id: String, seq: Int) {
        self.id = id
        self.seq = seq
    }
}

public struct AgentQueueSyncResponseMessagePayloadDelta: Codable, Sendable, Equatable {
    public var upserts: [AgentQueueSyncResponseMessagePayloadSnapshotItem]
    public var removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval]
    public var meta: AgentQueueSyncResponseMessagePayloadSnapshotMeta?

    public init(upserts: [AgentQueueSyncResponseMessagePayloadSnapshotItem], removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval], meta: AgentQueueSyncResponseMessagePayloadSnapshotMeta? = nil) {
        self.upserts = upserts
        self.removals = removals
        self.meta = meta
    }
}

public struct AgentQueueSyncResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var sync: AgentQueueSyncResponseMessagePayloadSync?
    public var snapshot: AgentQueueSyncResponseMessagePayloadSnapshot?
    public var delta: AgentQueueSyncResponseMessagePayloadDelta?
    public var error: String?

    public init(requestId: String, subscriptionId: String? = nil, sync: AgentQueueSyncResponseMessagePayloadSync? = nil, snapshot: AgentQueueSyncResponseMessagePayloadSnapshot? = nil, delta: AgentQueueSyncResponseMessagePayloadDelta? = nil, error: String? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.sync = sync
        self.snapshot = snapshot
        self.delta = delta
        self.error = error
    }
}

public struct AgentQueueSyncResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.sync.response"
    public var payload: AgentQueueSyncResponseMessagePayload

    public init(payload: AgentQueueSyncResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentQueueUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var epoch: String
    public var prevSeq: Int
    public var seq: Int
    public var event: AgentQueueSyncResponseMessagePayloadDelta

    public init(subscriptionId: String? = nil, epoch: String, prevSeq: Int, seq: Int, event: AgentQueueSyncResponseMessagePayloadDelta) {
        self.subscriptionId = subscriptionId
        self.epoch = epoch
        self.prevSeq = prevSeq
        self.seq = seq
        self.event = event
    }
}

public struct AgentQueueUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.update"
    public var payload: AgentQueueUpdateMessagePayload

    public init(payload: AgentQueueUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct AgentQueueWithdrawRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.withdraw.request"
    public var agentId: String
    public var messageId: String
    public var requestId: String

    public init(agentId: String, messageId: String, requestId: String) {
        self.agentId = agentId
        self.messageId = messageId
        self.requestId = requestId
    }
}

public struct AgentQueueWithdrawResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var messageId: String
    public var withdrawn: Bool
    public var item: AgentQueueSyncResponseMessagePayloadSnapshotItemValue?
    public var reason: String?
    public var error: String?

    public init(requestId: String, agentId: String, messageId: String, withdrawn: Bool, item: AgentQueueSyncResponseMessagePayloadSnapshotItemValue? = nil, reason: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.messageId = messageId
        self.withdrawn = withdrawn
        self.item = item
        self.reason = reason
        self.error = error
    }
}

public struct AgentQueueWithdrawResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.queue.withdraw.response"
    public var payload: AgentQueueWithdrawResponseMessagePayload

    public init(payload: AgentQueueWithdrawResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentRefreshedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "agent_refreshed"
    public var historyDiverged: Bool?
    public var agentId: String
    public var requestId: String
    public var timelineSize: Double?

    public init(historyDiverged: Bool? = nil, agentId: String, requestId: String, timelineSize: Double? = nil) {
        self.historyDiverged = historyDiverged
        self.agentId = agentId
        self.requestId = requestId
        self.timelineSize = timelineSize
    }
}

public struct AgentResumedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "agent_resumed"
    public var agent: AgentSnapshot
    public var agentId: String
    public var requestId: String
    public var timelineSize: Double?

    public init(agent: AgentSnapshot, agentId: String, requestId: String, timelineSize: Double? = nil) {
        self.agent = agent
        self.agentId = agentId
        self.requestId = requestId
        self.timelineSize = timelineSize
    }
}

public struct AgentSkillOperationAdd: Codable, Sendable, Equatable {
    public var kind: String = "add"
    public var name: String

    public init(name: String) {
        self.name = name
    }
}

public struct AgentSkillOperationUpdate: Codable, Sendable, Equatable {
    public var kind: String = "update"
    public var name: String

    public init(name: String) {
        self.name = name
    }
}

public struct AgentSkillOperationDelete: Codable, Sendable, Equatable {
    public var kind: String = "delete"
    public var name: String

    public init(name: String) {
        self.name = name
    }
}

public enum AgentSkillOperation: Codable, Sendable, Equatable {
    case add(AgentSkillOperationAdd)
    case update(AgentSkillOperationUpdate)
    case delete(AgentSkillOperationDelete)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "add":
            if let v = try? AgentSkillOperationAdd(from: decoder) { self = .add(v) } else { self = .unrecognized(raw) }
        case "update":
            if let v = try? AgentSkillOperationUpdate(from: decoder) { self = .update(v) } else { self = .unrecognized(raw) }
        case "delete":
            if let v = try? AgentSkillOperationDelete(from: decoder) { self = .delete(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .add(let v): try v.encode(to: encoder)
        case .update(let v): try v.encode(to: encoder)
        case .delete(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentSkillSelectionAll: Codable, Sendable, Equatable {
    public var mode: String = "all"

    public init() {
    }
}

public struct AgentSkillSelectionCustom: Codable, Sendable, Equatable {
    public var mode: String = "custom"
    public var skills: [String]

    public init(skills: [String]) {
        self.skills = skills
    }
}

public enum AgentSkillSelection: Codable, Sendable, Equatable {
    case all(AgentSkillSelectionAll)
    case custom(AgentSkillSelectionCustom)
    case unrecognized(JSONValue)

    public static let discriminator = "mode"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["mode"]?.stringValue {
        case "all":
            if let v = try? AgentSkillSelectionAll(from: decoder) { self = .all(v) } else { self = .unrecognized(raw) }
        case "custom":
            if let v = try? AgentSkillSelectionCustom(from: decoder) { self = .custom(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .all(let v): try v.encode(to: encoder)
        case .custom(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct AgentSkillsConfirmation: Codable, Sendable, Equatable {
    public var removals: [String]

    public init(removals: [String]) {
        self.removals = removals
    }
}

public struct AgentSkillsGetStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.get_status.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct AgentSkillsGetStatusResponsePayload: Codable, Sendable, Equatable {
    public var state: String
    public var ops: [AgentSkillOperation]
    public var available: [String]
    public var installed: [String]
    public var selection: AgentSkillSelection
    public var requestId: String

    public init(state: String, ops: [AgentSkillOperation], available: [String], installed: [String], selection: AgentSkillSelection, requestId: String) {
        self.state = state
        self.ops = ops
        self.available = available
        self.installed = installed
        self.selection = selection
        self.requestId = requestId
    }
}

public struct AgentSkillsGetStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.get_status.response"
    public var payload: AgentSkillsGetStatusResponsePayload

    public init(payload: AgentSkillsGetStatusResponsePayload) {
        self.payload = payload
    }
}

public struct AgentSkillsImportLegacySelectionRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.import_legacy_selection.request"
    public var requestId: String
    public var selection: AgentSkillSelection

    public init(requestId: String, selection: AgentSkillSelection) {
        self.requestId = requestId
        self.selection = selection
    }
}

public struct AgentSkillsImportLegacySelectionResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var imported: Bool
    public var selection: AgentSkillSelection

    public init(requestId: String, imported: Bool, selection: AgentSkillSelection) {
        self.requestId = requestId
        self.imported = imported
        self.selection = selection
    }
}

public struct AgentSkillsImportLegacySelectionResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.import_legacy_selection.response"
    public var payload: AgentSkillsImportLegacySelectionResponsePayload

    public init(payload: AgentSkillsImportLegacySelectionResponsePayload) {
        self.payload = payload
    }
}

public struct AgentSkillsReconcileRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.reconcile.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct AgentSkillsReconcileResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.reconcile.response"
    public var payload: AgentSkillsGetStatusResponsePayload

    public init(payload: AgentSkillsGetStatusResponsePayload) {
        self.payload = payload
    }
}

public struct AgentSkillsSaveResult: Codable, Sendable, Equatable {
    public var state: String
    public var ops: [AgentSkillOperation]
    public var available: [String]
    public var installed: [String]
    public var selection: AgentSkillSelection
    public var confirmationRequired: AgentSkillsConfirmation?

    public init(state: String, ops: [AgentSkillOperation], available: [String], installed: [String], selection: AgentSkillSelection, confirmationRequired: AgentSkillsConfirmation? = nil) {
        self.state = state
        self.ops = ops
        self.available = available
        self.installed = installed
        self.selection = selection
        self.confirmationRequired = confirmationRequired
    }
}

public struct AgentSkillsSaveSelectionRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.save_selection.request"
    public var requestId: String
    public var selection: AgentSkillSelection
    public var confirmedRemovals: [String]?

    public init(requestId: String, selection: AgentSkillSelection, confirmedRemovals: [String]? = nil) {
        self.requestId = requestId
        self.selection = selection
        self.confirmedRemovals = confirmedRemovals
    }
}

public struct AgentSkillsSaveSelectionResponsePayload: Codable, Sendable, Equatable {
    public var state: String
    public var ops: [AgentSkillOperation]
    public var available: [String]
    public var installed: [String]
    public var selection: AgentSkillSelection
    public var confirmationRequired: AgentSkillsConfirmation?
    public var requestId: String

    public init(state: String, ops: [AgentSkillOperation], available: [String], installed: [String], selection: AgentSkillSelection, confirmationRequired: AgentSkillsConfirmation? = nil, requestId: String) {
        self.state = state
        self.ops = ops
        self.available = available
        self.installed = installed
        self.selection = selection
        self.confirmationRequired = confirmationRequired
        self.requestId = requestId
    }
}

public struct AgentSkillsSaveSelectionResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.save_selection.response"
    public var payload: AgentSkillsSaveSelectionResponsePayload

    public init(payload: AgentSkillsSaveSelectionResponsePayload) {
        self.payload = payload
    }
}

public struct AgentSkillsStatus: Codable, Sendable, Equatable {
    public var state: String
    public var ops: [AgentSkillOperation]
    public var available: [String]
    public var installed: [String]
    public var selection: AgentSkillSelection

    public init(state: String, ops: [AgentSkillOperation], available: [String], installed: [String], selection: AgentSkillSelection) {
        self.state = state
        self.ops = ops
        self.available = available
        self.installed = installed
        self.selection = selection
    }
}

public struct AgentSkillsUninstallRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.uninstall.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct AgentSkillsUninstallResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.skills.uninstall.response"
    public var payload: AgentSkillsGetStatusResponsePayload

    public init(payload: AgentSkillsGetStatusResponsePayload) {
        self.payload = payload
    }
}

public struct AgentStatusMessagePayload: Codable, Sendable, Equatable {
    public var agentId: String
    public var status: String
    public var info: AgentSnapshot

    public init(agentId: String, status: String, info: AgentSnapshot) {
        self.agentId = agentId
        self.status = status
        self.info = info
    }
}

public struct AgentStatusMessage: Codable, Sendable, Equatable {
    public var type: String = "agent_status"
    public var payload: AgentStatusMessagePayload

    public init(payload: AgentStatusMessagePayload) {
        self.payload = payload
    }
}

public struct AgentTimelineAppendRequestItem: Codable, Sendable, Equatable {
    public var type: String = "plugin"
    public var id: String
    public var kind: String
    public var version: Int
    public var data: JSONValue

    public init(id: String, kind: String, version: Int, data: JSONValue) {
        self.id = id
        self.kind = kind
        self.version = version
        self.data = data
    }
}

public struct AgentTimelineAppendRequest: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.append.request"
    public var requestId: String
    public var agentId: String
    public var item: AgentTimelineAppendRequestItem

    public init(requestId: String, agentId: String, item: AgentTimelineAppendRequestItem) {
        self.requestId = requestId
        self.agentId = agentId
        self.item = item
    }
}

public struct AgentTimelineAppendResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var seq: Int
    public var epoch: String

    public init(requestId: String, seq: Int, epoch: String) {
        self.requestId = requestId
        self.seq = seq
        self.epoch = epoch
    }
}

public struct AgentTimelineAppendResponse: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.append.response"
    public var payload: AgentTimelineAppendResponsePayload

    public init(payload: AgentTimelineAppendResponsePayload) {
        self.payload = payload
    }
}

public struct AgentTimelineListPromptsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.list_prompts.request"
    public var agentId: String
    public var requestId: String

    public init(agentId: String, requestId: String) {
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct AgentTimelineListPromptsResponseMessagePayloadPrompt: Codable, Sendable, Equatable {
    public var seq: Int
    public var timestamp: String
    public var preview: String

    public init(seq: Int, timestamp: String, preview: String) {
        self.seq = seq
        self.timestamp = timestamp
        self.preview = preview
    }
}

public struct AgentTimelineListPromptsResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var epoch: String
    public var prompts: [AgentTimelineListPromptsResponseMessagePayloadPrompt]
    public var error: String?

    public init(requestId: String, agentId: String, epoch: String, prompts: [AgentTimelineListPromptsResponseMessagePayloadPrompt], error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.epoch = epoch
        self.prompts = prompts
        self.error = error
    }
}

public struct AgentTimelineListPromptsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.list_prompts.response"
    public var payload: AgentTimelineListPromptsResponseMessagePayload

    public init(payload: AgentTimelineListPromptsResponseMessagePayload) {
        self.payload = payload
    }
}

public struct AgentTimelineReplacementMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var epoch: String

    public init(subscriptionId: String? = nil, agentId: String, epoch: String) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.epoch = epoch
    }
}

public struct AgentTimelineReplacementMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.replacement"
    public var payload: AgentTimelineReplacementMessagePayload

    public init(payload: AgentTimelineReplacementMessagePayload) {
        self.payload = payload
    }
}

public struct AgentTimelineRewindMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentId: String
    public var epoch: String
    public var seq: Int
    public var retireFromSeq: Int

    public init(subscriptionId: String? = nil, agentId: String, epoch: String, seq: Int, retireFromSeq: Int) {
        self.subscriptionId = subscriptionId
        self.agentId = agentId
        self.epoch = epoch
        self.seq = seq
        self.retireFromSeq = retireFromSeq
    }
}

public struct AgentTimelineRewindMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.rewind"
    public var payload: AgentTimelineRewindMessagePayload

    public init(payload: AgentTimelineRewindMessagePayload) {
        self.payload = payload
    }
}

public struct ArchiveHeadMeta: Codable, Sendable, Equatable {
    public var hasOlder: Bool
    public var complete: Bool

    public init(hasOlder: Bool, complete: Bool) {
        self.hasOlder = hasOlder
        self.complete = complete
    }
}

public struct ArchiveWorkspaceRequest: Codable, Sendable, Equatable {
    public var type: String = "archive_workspace_request"
    public var workspaceId: String
    public var force: Bool?
    public var requestId: String

    public init(workspaceId: String, force: Bool? = nil, requestId: String) {
        self.workspaceId = workspaceId
        self.force = force
        self.requestId = requestId
    }
}

public struct ArchiveWorkspaceResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var archivedAt: String?
    public var error: String?
    public var removedDirectory: Bool?
    public var directoryLeftBehind: PaseoWorktreeArchiveResponsePayloadDirectoryLeftBehind?
    public var canceled: Bool?
    public var warnings: [PaseoWorktreeArchiveResponsePayloadWarning]?

    public init(requestId: String, workspaceId: String, archivedAt: String? = nil, error: String? = nil, removedDirectory: Bool? = nil, directoryLeftBehind: PaseoWorktreeArchiveResponsePayloadDirectoryLeftBehind? = nil, canceled: Bool? = nil, warnings: [PaseoWorktreeArchiveResponsePayloadWarning]? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.archivedAt = archivedAt
        self.error = error
        self.removedDirectory = removedDirectory
        self.directoryLeftBehind = directoryLeftBehind
        self.canceled = canceled
        self.warnings = warnings
    }
}

public struct ArchiveWorkspaceResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "archive_workspace_response"
    public var payload: ArchiveWorkspaceResponseMessagePayload

    public init(payload: ArchiveWorkspaceResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ArchivedAgentHeadItem: Codable, Sendable, Equatable {
    public var id: String
    public var title: String?
    public var provider: String
    public var archivedAt: String

    public init(id: String, title: String? = nil, provider: String, archivedAt: String) {
        self.id = id
        self.title = title
        self.provider = provider
        self.archivedAt = archivedAt
    }
}

public struct ArchivedAgentHeadSyncRequestMessageArgs: Codable, Sendable, Equatable {
    public var workspaceId: String

    public init(workspaceId: String) {
        self.workspaceId = workspaceId
    }
}

public struct ArchivedAgentHeadSyncRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.archive.sync.request"
    public var requestId: String
    public var args: ArchivedAgentHeadSyncRequestMessageArgs
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: AgentQueueSyncRequestMessageSync?
    public var page: AgentQueueSyncRequestMessagePage?

    public init(requestId: String, args: ArchivedAgentHeadSyncRequestMessageArgs, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: AgentQueueSyncRequestMessageSync? = nil, page: AgentQueueSyncRequestMessagePage? = nil) {
        self.requestId = requestId
        self.args = args
        self.subscribe = subscribe
        self.sync = sync
        self.page = page
    }
}

public struct ArchivedAgentHeadSyncResponseMessagePayloadSnapshotItem: Codable, Sendable, Equatable {
    public var seq: Int
    public var value: ArchivedAgentHeadItem

    public init(seq: Int, value: ArchivedAgentHeadItem) {
        self.seq = seq
        self.value = value
    }
}

public struct ArchivedAgentHeadSyncResponseMessagePayloadSnapshot: Codable, Sendable, Equatable {
    public var items: [ArchivedAgentHeadSyncResponseMessagePayloadSnapshotItem]
    public var meta: ArchiveHeadMeta

    public init(items: [ArchivedAgentHeadSyncResponseMessagePayloadSnapshotItem], meta: ArchiveHeadMeta) {
        self.items = items
        self.meta = meta
    }
}

public struct ArchivedAgentHeadSyncResponseMessagePayloadDelta: Codable, Sendable, Equatable {
    public var upserts: [ArchivedAgentHeadSyncResponseMessagePayloadSnapshotItem]
    public var removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval]
    public var meta: ArchiveHeadMeta?

    public init(upserts: [ArchivedAgentHeadSyncResponseMessagePayloadSnapshotItem], removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval], meta: ArchiveHeadMeta? = nil) {
        self.upserts = upserts
        self.removals = removals
        self.meta = meta
    }
}

public struct ArchivedAgentHeadSyncResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var sync: AgentQueueSyncResponseMessagePayloadSync?
    public var snapshot: ArchivedAgentHeadSyncResponseMessagePayloadSnapshot?
    public var delta: ArchivedAgentHeadSyncResponseMessagePayloadDelta?
    public var error: String?

    public init(requestId: String, subscriptionId: String? = nil, sync: AgentQueueSyncResponseMessagePayloadSync? = nil, snapshot: ArchivedAgentHeadSyncResponseMessagePayloadSnapshot? = nil, delta: ArchivedAgentHeadSyncResponseMessagePayloadDelta? = nil, error: String? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.sync = sync
        self.snapshot = snapshot
        self.delta = delta
        self.error = error
    }
}

public struct ArchivedAgentHeadSyncResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.archive.sync.response"
    public var payload: ArchivedAgentHeadSyncResponseMessagePayload

    public init(payload: ArchivedAgentHeadSyncResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ArchivedAgentHeadUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var epoch: String
    public var prevSeq: Int
    public var seq: Int
    public var event: ArchivedAgentHeadSyncResponseMessagePayloadDelta

    public init(subscriptionId: String? = nil, epoch: String, prevSeq: Int, seq: Int, event: ArchivedAgentHeadSyncResponseMessagePayloadDelta) {
        self.subscriptionId = subscriptionId
        self.epoch = epoch
        self.prevSeq = prevSeq
        self.seq = seq
        self.event = event
    }
}

public struct ArchivedAgentHeadUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.archive.update"
    public var payload: ArchivedAgentHeadUpdateMessagePayload

    public init(payload: ArchivedAgentHeadUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct ArchivedWorkspaceHeadItemAgent: Codable, Sendable, Equatable {
    public var id: String
    public var title: String?
    public var provider: String

    public init(id: String, title: String? = nil, provider: String) {
        self.id = id
        self.title = title
        self.provider = provider
    }
}

public struct ArchivedWorkspaceHeadItem: Codable, Sendable, Equatable {
    public var workspaceId: String
    public var projectId: String?
    public var projectName: String?
    public var name: String
    public var branch: String?
    public var archivedAt: String
    public var agents: [ArchivedWorkspaceHeadItemAgent]
    public var background: Bool

    public init(workspaceId: String, projectId: String? = nil, projectName: String? = nil, name: String, branch: String? = nil, archivedAt: String, agents: [ArchivedWorkspaceHeadItemAgent], background: Bool) {
        self.workspaceId = workspaceId
        self.projectId = projectId
        self.projectName = projectName
        self.name = name
        self.branch = branch
        self.archivedAt = archivedAt
        self.agents = agents
        self.background = background
    }
}

public struct ArchivedWorkspaceHeadSyncRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.sync.request"
    public var requestId: String
    public var args: [String: JSONValue]
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: AgentQueueSyncRequestMessageSync?
    public var page: AgentQueueSyncRequestMessagePage?

    public init(requestId: String, args: [String: JSONValue], subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: AgentQueueSyncRequestMessageSync? = nil, page: AgentQueueSyncRequestMessagePage? = nil) {
        self.requestId = requestId
        self.args = args
        self.subscribe = subscribe
        self.sync = sync
        self.page = page
    }
}

public struct ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshotItem: Codable, Sendable, Equatable {
    public var seq: Int
    public var value: ArchivedWorkspaceHeadItem

    public init(seq: Int, value: ArchivedWorkspaceHeadItem) {
        self.seq = seq
        self.value = value
    }
}

public struct ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshot: Codable, Sendable, Equatable {
    public var items: [ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshotItem]
    public var meta: ArchiveHeadMeta

    public init(items: [ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshotItem], meta: ArchiveHeadMeta) {
        self.items = items
        self.meta = meta
    }
}

public struct ArchivedWorkspaceHeadSyncResponseMessagePayloadDelta: Codable, Sendable, Equatable {
    public var upserts: [ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshotItem]
    public var removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval]
    public var meta: ArchiveHeadMeta?

    public init(upserts: [ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshotItem], removals: [AgentQueueSyncResponseMessagePayloadDeltaRemoval], meta: ArchiveHeadMeta? = nil) {
        self.upserts = upserts
        self.removals = removals
        self.meta = meta
    }
}

public struct ArchivedWorkspaceHeadSyncResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var sync: AgentQueueSyncResponseMessagePayloadSync?
    public var snapshot: ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshot?
    public var delta: ArchivedWorkspaceHeadSyncResponseMessagePayloadDelta?
    public var error: String?

    public init(requestId: String, subscriptionId: String? = nil, sync: AgentQueueSyncResponseMessagePayloadSync? = nil, snapshot: ArchivedWorkspaceHeadSyncResponseMessagePayloadSnapshot? = nil, delta: ArchivedWorkspaceHeadSyncResponseMessagePayloadDelta? = nil, error: String? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.sync = sync
        self.snapshot = snapshot
        self.delta = delta
        self.error = error
    }
}

public struct ArchivedWorkspaceHeadSyncResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.sync.response"
    public var payload: ArchivedWorkspaceHeadSyncResponseMessagePayload

    public init(payload: ArchivedWorkspaceHeadSyncResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ArchivedWorkspaceHeadUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var epoch: String
    public var prevSeq: Int
    public var seq: Int
    public var event: ArchivedWorkspaceHeadSyncResponseMessagePayloadDelta

    public init(subscriptionId: String? = nil, epoch: String, prevSeq: Int, seq: Int, event: ArchivedWorkspaceHeadSyncResponseMessagePayloadDelta) {
        self.subscriptionId = subscriptionId
        self.epoch = epoch
        self.prevSeq = prevSeq
        self.seq = seq
        self.event = event
    }
}

public struct ArchivedWorkspaceHeadUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.update"
    public var payload: ArchivedWorkspaceHeadUpdateMessagePayload

    public init(payload: ArchivedWorkspaceHeadUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct ArchivedWorkspacePayload: Codable, Sendable, Equatable {
    public var workspaceId: String
    public var projectId: String?
    public var projectName: String?
    public var name: String
    public var branch: String?
    public var archivedAt: String
    public var agents: [ArchivedWorkspaceHeadItemAgent]

    public init(workspaceId: String, projectId: String? = nil, projectName: String? = nil, name: String, branch: String? = nil, archivedAt: String, agents: [ArchivedWorkspaceHeadItemAgent]) {
        self.workspaceId = workspaceId
        self.projectId = projectId
        self.projectName = projectName
        self.name = name
        self.branch = branch
        self.archivedAt = archivedAt
        self.agents = agents
    }
}

public struct ArtifactMessagePayload: Codable, Sendable, Equatable {
    public var type: String
    public var id: String
    public var title: String
    public var content: String
    public var isBase64: Bool

    public init(type: String, id: String, title: String, content: String, isBase64: Bool) {
        self.type = type
        self.id = id
        self.title = title
        self.content = content
        self.isBase64 = isBase64
    }
}

public struct ArtifactMessage: Codable, Sendable, Equatable {
    public var type: String = "artifact"
    public var payload: ArtifactMessagePayload

    public init(payload: ArtifactMessagePayload) {
        self.payload = payload
    }
}

public struct AssistantChunkMessagePayload: Codable, Sendable, Equatable {
    public var chunk: String

    public init(chunk: String) {
        self.chunk = chunk
    }
}

public struct AssistantChunkMessage: Codable, Sendable, Equatable {
    public var type: String = "assistant_chunk"
    public var payload: AssistantChunkMessagePayload

    public init(payload: AssistantChunkMessagePayload) {
        self.payload = payload
    }
}

public struct AudioOutputMessagePayload: Codable, Sendable, Equatable {
    public var audio: String
    public var format: String
    public var id: String
    public var isVoiceMode: Bool
    public var groupId: String?
    public var chunkIndex: Int?
    public var isLastChunk: Bool?

    public init(audio: String, format: String, id: String, isVoiceMode: Bool, groupId: String? = nil, chunkIndex: Int? = nil, isLastChunk: Bool? = nil) {
        self.audio = audio
        self.format = format
        self.id = id
        self.isVoiceMode = isVoiceMode
        self.groupId = groupId
        self.chunkIndex = chunkIndex
        self.isLastChunk = isLastChunk
    }
}

public struct AudioOutputMessage: Codable, Sendable, Equatable {
    public var type: String = "audio_output"
    public var payload: AudioOutputMessagePayload

    public init(payload: AudioOutputMessagePayload) {
        self.payload = payload
    }
}

public struct AudioPlayedMessage: Codable, Sendable, Equatable {
    public var type: String = "audio_played"
    public var id: String

    public init(id: String) {
        self.id = id
    }
}

public struct BrowserHostRegisterRequest: Codable, Sendable, Equatable {
    public var type: String = "browser.host.register.request"
    public var requestId: String
    public var hostKind: String
    public var label: String?
    public var instanceId: String?
    public var supportedCommands: [String]

    public init(requestId: String, hostKind: String, label: String? = nil, instanceId: String? = nil, supportedCommands: [String]) {
        self.requestId = requestId
        self.hostKind = hostKind
        self.label = label
        self.instanceId = instanceId
        self.supportedCommands = supportedCommands
    }
}

public struct BrowserHostRegisterResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String

    public init(requestId: String, subscriptionId: String) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
    }
}

public struct BrowserHostRegisterResponse: Codable, Sendable, Equatable {
    public var type: String = "browser.host.register.response"
    public var payload: BrowserHostRegisterResponsePayload

    public init(payload: BrowserHostRegisterResponsePayload) {
        self.payload = payload
    }
}

public struct CancelAgentResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: String
    public var agent: AgentSnapshot?
    public var error: String?

    public init(requestId: String, agentId: String, agent: AgentSnapshot? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.agent = agent
        self.error = error
    }
}

public struct CancelAgentResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "cancel_agent_response"
    public var payload: CancelAgentResponseMessagePayload

    public init(payload: CancelAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct CheckoutCheckDetailsOutput: Codable, Sendable, Equatable {
    public var title: String?
    public var summary: String?
    public var text: String?

    public init(title: String? = nil, summary: String? = nil, text: String? = nil) {
        self.title = title
        self.summary = summary
        self.text = text
    }
}

public struct CheckoutCheckDetailsAnnotation: Codable, Sendable, Equatable {
    public var path: String?
    public var startLine: Double?
    public var endLine: Double?
    public var annotationLevel: String?
    public var message: String?
    public var title: String?
    public var rawDetails: String?

    public init(path: String? = nil, startLine: Double? = nil, endLine: Double? = nil, annotationLevel: String? = nil, message: String? = nil, title: String? = nil, rawDetails: String? = nil) {
        self.path = path
        self.startLine = startLine
        self.endLine = endLine
        self.annotationLevel = annotationLevel
        self.message = message
        self.title = title
        self.rawDetails = rawDetails
    }
}

public struct CheckoutCheckDetailsFailedJob: Codable, Sendable, Equatable {
    public var jobId: Double
    public var name: String
    public var status: String?
    public var conclusion: String?
    public var url: String?
    public var logTail: String?
    public var logTruncated: Bool?

    public init(jobId: Double, name: String, status: String? = nil, conclusion: String? = nil, url: String? = nil, logTail: String? = nil, logTruncated: Bool? = nil) {
        self.jobId = jobId
        self.name = name
        self.status = status
        self.conclusion = conclusion
        self.url = url
        self.logTail = logTail
        self.logTruncated = logTruncated
    }
}

public struct CheckoutCheckDetailsPipelineStageJob: Codable, Sendable, Equatable {
    public var id: Double
    public var name: String
    public var stage: String
    public var status: String
    public var rawStatus: String?
    public var url: String?
    public var allowFailure: Bool?
    public var durationSeconds: Double?

    public init(id: Double, name: String, stage: String, status: String, rawStatus: String? = nil, url: String? = nil, allowFailure: Bool? = nil, durationSeconds: Double? = nil) {
        self.id = id
        self.name = name
        self.stage = stage
        self.status = status
        self.rawStatus = rawStatus
        self.url = url
        self.allowFailure = allowFailure
        self.durationSeconds = durationSeconds
    }
}

public struct CheckoutCheckDetailsPipelineStage: Codable, Sendable, Equatable {
    public var name: String
    public var status: String
    public var jobs: [CheckoutCheckDetailsPipelineStageJob]?

    public init(name: String, status: String, jobs: [CheckoutCheckDetailsPipelineStageJob]? = nil) {
        self.name = name
        self.status = status
        self.jobs = jobs
    }
}

public struct CheckoutCheckDetailsPipeline: Codable, Sendable, Equatable {
    public var id: Double
    public var status: String
    public var rawStatus: String?
    public var url: String?
    public var ref: String?
    public var sha: String?
    public var stages: [CheckoutCheckDetailsPipelineStage]?

    public init(id: Double, status: String, rawStatus: String? = nil, url: String? = nil, ref: String? = nil, sha: String? = nil, stages: [CheckoutCheckDetailsPipelineStage]? = nil) {
        self.id = id
        self.status = status
        self.rawStatus = rawStatus
        self.url = url
        self.ref = ref
        self.sha = sha
        self.stages = stages
    }
}

public struct CheckoutCheckDetails: Codable, Sendable, Equatable {
    public var checkRunId: Double
    public var workflowRunId: Double?
    public var name: String
    public var status: String?
    public var conclusion: String?
    public var url: String?
    public var detailsUrl: String?
    public var output: CheckoutCheckDetailsOutput?
    public var annotations: [CheckoutCheckDetailsAnnotation]?
    public var failedJobs: [CheckoutCheckDetailsFailedJob]?
    public var truncated: Bool?
    public var pipeline: CheckoutCheckDetailsPipeline?

    public init(checkRunId: Double, workflowRunId: Double? = nil, name: String, status: String? = nil, conclusion: String? = nil, url: String? = nil, detailsUrl: String? = nil, output: CheckoutCheckDetailsOutput? = nil, annotations: [CheckoutCheckDetailsAnnotation]? = nil, failedJobs: [CheckoutCheckDetailsFailedJob]? = nil, truncated: Bool? = nil, pipeline: CheckoutCheckDetailsPipeline? = nil) {
        self.checkRunId = checkRunId
        self.workflowRunId = workflowRunId
        self.name = name
        self.status = status
        self.conclusion = conclusion
        self.url = url
        self.detailsUrl = detailsUrl
        self.output = output
        self.annotations = annotations
        self.failedJobs = failedJobs
        self.truncated = truncated
        self.pipeline = pipeline
    }
}

public struct CheckoutCommitFileDiffRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.commits.file_diff.request"
    public var cwd: String
    public var sha: String
    public var path: String
    public var requestId: String

    public init(cwd: String, sha: String, path: String, requestId: String) {
        self.cwd = cwd
        self.sha = sha
        self.path = path
        self.requestId = requestId
    }
}

public struct CheckoutCommitFileDiffResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var sha: String
    public var path: String
    public var file: CheckoutDiffGetResponsePayloadFile?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, sha: String, path: String, file: CheckoutDiffGetResponsePayloadFile? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.sha = sha
        self.path = path
        self.file = file
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutCommitFileDiffResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.commits.file_diff.response"
    public var payload: CheckoutCommitFileDiffResponsePayload

    public init(payload: CheckoutCommitFileDiffResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutCommitsListRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.commits.list.request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutCommitsListResponsePayloadCommitFile: Codable, Sendable, Equatable {
    public var path: String
    public var additions: Double
    public var deletions: Double
    public var status: String?

    public init(path: String, additions: Double, deletions: Double, status: String? = nil) {
        self.path = path
        self.additions = additions
        self.deletions = deletions
        self.status = status
    }
}

public struct CheckoutCommitsListResponsePayloadCommit: Codable, Sendable, Equatable {
    public var sha: String
    public var shortSha: String
    public var subject: String
    public var authorName: String
    public var authorDate: String
    public var isOnRemote: Bool
    public var isOnBase: Bool?
    public var files: [CheckoutCommitsListResponsePayloadCommitFile]

    public init(sha: String, shortSha: String, subject: String, authorName: String, authorDate: String, isOnRemote: Bool, isOnBase: Bool? = nil, files: [CheckoutCommitsListResponsePayloadCommitFile]) {
        self.sha = sha
        self.shortSha = shortSha
        self.subject = subject
        self.authorName = authorName
        self.authorDate = authorDate
        self.isOnRemote = isOnRemote
        self.isOnBase = isOnBase
        self.files = files
    }
}

public struct CheckoutCommitsListResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var baseRef: String?
    public var commits: [CheckoutCommitsListResponsePayloadCommit]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, baseRef: String? = nil, commits: [CheckoutCommitsListResponsePayloadCommit], error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.baseRef = baseRef
        self.commits = commits
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutCommitsListResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.commits.list.response"
    public var payload: CheckoutCommitsListResponsePayload

    public init(payload: CheckoutCommitsListResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutDiffUpdatePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var cwd: String
    public var files: [CheckoutDiffGetResponsePayloadFile]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var diffTooLarge: Bool?

    public init(subscriptionId: String, cwd: String, files: [CheckoutDiffGetResponsePayloadFile], error: CheckoutDiffGetResponsePayloadError? = nil, diffTooLarge: Bool? = nil) {
        self.subscriptionId = subscriptionId
        self.cwd = cwd
        self.files = files
        self.error = error
        self.diffTooLarge = diffTooLarge
    }
}

public struct CheckoutDiffUpdate: Codable, Sendable, Equatable {
    public var type: String = "checkout_diff_update"
    public var payload: CheckoutDiffUpdatePayload

    public init(payload: CheckoutDiffUpdatePayload) {
        self.payload = payload
    }
}

public struct CheckoutDiscardChangesRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.discard_changes.request"
    public var cwd: String
    public var paths: [String]
    public var requestId: String

    public init(cwd: String, paths: [String], requestId: String) {
        self.cwd = cwd
        self.paths = paths
        self.requestId = requestId
    }
}

public struct CheckoutDiscardChangesResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.discard_changes.response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutForgeGetCheckDetailsRequest: Codable, Sendable, Equatable {
    public var cwd: String
    public var repoOwner: String?
    public var repoName: String?
    public var checkRunId: Int?
    public var workflowRunId: Int?
    public var changeRequestNumber: Int?
    public var requestId: String
    public var type: String = "checkout.forge.get_check_details.request"

    public init(cwd: String, repoOwner: String? = nil, repoName: String? = nil, checkRunId: Int? = nil, workflowRunId: Int? = nil, changeRequestNumber: Int? = nil, requestId: String) {
        self.cwd = cwd
        self.repoOwner = repoOwner
        self.repoName = repoName
        self.checkRunId = checkRunId
        self.workflowRunId = workflowRunId
        self.changeRequestNumber = changeRequestNumber
        self.requestId = requestId
    }
}

public struct CheckoutForgeGetCheckDetailsResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var success: Bool
    public var details: CheckoutCheckDetails?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, success: Bool, details: CheckoutCheckDetails? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.success = success
        self.details = details
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutForgeGetCheckDetailsResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.forge.get_check_details.response"
    public var payload: CheckoutForgeGetCheckDetailsResponsePayload

    public init(payload: CheckoutForgeGetCheckDetailsResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutForgeSetAutoMergeRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.forge.set_auto_merge.request"
    public var cwd: String
    public var enabled: Bool
    public var mergeMethod: String?
    public var requestId: String

    public init(cwd: String, enabled: Bool, mergeMethod: String? = nil, requestId: String) {
        self.cwd = cwd
        self.enabled = enabled
        self.mergeMethod = mergeMethod
        self.requestId = requestId
    }
}

public struct CheckoutForgeSetAutoMergeResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var enabled: Bool
    public var success: Bool
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, enabled: Bool, success: Bool, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.enabled = enabled
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutForgeSetAutoMergeResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.forge.set_auto_merge.response"
    public var payload: CheckoutForgeSetAutoMergeResponsePayload

    public init(payload: CheckoutForgeSetAutoMergeResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutGithubGetCheckDetailsRequest: Codable, Sendable, Equatable {
    public var cwd: String
    public var repoOwner: String?
    public var repoName: String?
    public var checkRunId: Int?
    public var workflowRunId: Int?
    public var changeRequestNumber: Int?
    public var requestId: String
    public var type: String = "checkout.github.get_check_details.request"

    public init(cwd: String, repoOwner: String? = nil, repoName: String? = nil, checkRunId: Int? = nil, workflowRunId: Int? = nil, changeRequestNumber: Int? = nil, requestId: String) {
        self.cwd = cwd
        self.repoOwner = repoOwner
        self.repoName = repoName
        self.checkRunId = checkRunId
        self.workflowRunId = workflowRunId
        self.changeRequestNumber = changeRequestNumber
        self.requestId = requestId
    }
}

public struct CheckoutGithubGetCheckDetailsResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.github.get_check_details.response"
    public var payload: CheckoutForgeGetCheckDetailsResponsePayload

    public init(payload: CheckoutForgeGetCheckDetailsResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutGithubSetAutoMergeRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.github.set_auto_merge.request"
    public var cwd: String
    public var enabled: Bool
    public var mergeMethod: String?
    public var requestId: String

    public init(cwd: String, enabled: Bool, mergeMethod: String? = nil, requestId: String) {
        self.cwd = cwd
        self.enabled = enabled
        self.mergeMethod = mergeMethod
        self.requestId = requestId
    }
}

public struct CheckoutGithubSetAutoMergeResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.github.set_auto_merge.response"
    public var payload: CheckoutForgeSetAutoMergeResponsePayload

    public init(payload: CheckoutForgeSetAutoMergeResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutMergeFromBaseRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_merge_from_base_request"
    public var cwd: String
    public var baseRef: String?
    public var requireCleanTarget: Bool?
    public var requestId: String

    public init(cwd: String, baseRef: String? = nil, requireCleanTarget: Bool? = nil, requestId: String) {
        self.cwd = cwd
        self.baseRef = baseRef
        self.requireCleanTarget = requireCleanTarget
        self.requestId = requestId
    }
}

public struct CheckoutMergeFromBaseResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_merge_from_base_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutPrMergeRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_merge_request"
    public var cwd: String
    public var mergeMethod: String
    public var requestId: String

    public init(cwd: String, mergeMethod: String, requestId: String) {
        self.cwd = cwd
        self.mergeMethod = mergeMethod
        self.requestId = requestId
    }
}

public struct CheckoutPrMergeResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_merge_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutPrStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_status_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutPrStatusResponsePayloadStatusCheck: Codable, Sendable, Equatable {
    public var name: String
    public var status: String
    public var url: String?
    public var workflow: String?
    public var duration: String?
    public var checkRunId: Double?
    public var workflowRunId: Double?
    public var traits: [String]?

    public init(name: String, status: String, url: String? = nil, workflow: String? = nil, duration: String? = nil, checkRunId: Double? = nil, workflowRunId: Double? = nil, traits: [String]? = nil) {
        self.name = name
        self.status = status
        self.url = url
        self.workflow = workflow
        self.duration = duration
        self.checkRunId = checkRunId
        self.workflowRunId = workflowRunId
        self.traits = traits
    }
}

public struct CheckoutPrStatusResponsePayloadStatusGithubAutoMergeRequest: Codable, Sendable, Equatable {
    public var enabledAt: String?
    public var mergeMethod: String?
    public var enabledBy: String?

    public init(enabledAt: String? = nil, mergeMethod: String? = nil, enabledBy: String? = nil) {
        self.enabledAt = enabledAt
        self.mergeMethod = mergeMethod
        self.enabledBy = enabledBy
    }
}

public struct CheckoutPrStatusResponsePayloadStatusGithubRepository: Codable, Sendable, Equatable {
    public var autoMergeAllowed: Bool?
    public var mergeCommitAllowed: Bool?
    public var squashMergeAllowed: Bool?
    public var rebaseMergeAllowed: Bool?
    public var viewerDefaultMergeMethod: String?

    public init(autoMergeAllowed: Bool? = nil, mergeCommitAllowed: Bool? = nil, squashMergeAllowed: Bool? = nil, rebaseMergeAllowed: Bool? = nil, viewerDefaultMergeMethod: String? = nil) {
        self.autoMergeAllowed = autoMergeAllowed
        self.mergeCommitAllowed = mergeCommitAllowed
        self.squashMergeAllowed = squashMergeAllowed
        self.rebaseMergeAllowed = rebaseMergeAllowed
        self.viewerDefaultMergeMethod = viewerDefaultMergeMethod
    }
}

public struct CheckoutPrStatusResponsePayloadStatusGithub: Codable, Sendable, Equatable {
    public var mergeStateStatus: String?
    public var autoMergeRequest: CheckoutPrStatusResponsePayloadStatusGithubAutoMergeRequest?
    public var viewerCanEnableAutoMerge: Bool?
    public var viewerCanDisableAutoMerge: Bool?
    public var viewerCanMergeAsAdmin: Bool?
    public var viewerCanUpdateBranch: Bool?
    public var repository: CheckoutPrStatusResponsePayloadStatusGithubRepository?
    public var isMergeQueueEnabled: Bool?
    public var isInMergeQueue: Bool?

    public init(mergeStateStatus: String? = nil, autoMergeRequest: CheckoutPrStatusResponsePayloadStatusGithubAutoMergeRequest? = nil, viewerCanEnableAutoMerge: Bool? = nil, viewerCanDisableAutoMerge: Bool? = nil, viewerCanMergeAsAdmin: Bool? = nil, viewerCanUpdateBranch: Bool? = nil, repository: CheckoutPrStatusResponsePayloadStatusGithubRepository? = nil, isMergeQueueEnabled: Bool? = nil, isInMergeQueue: Bool? = nil) {
        self.mergeStateStatus = mergeStateStatus
        self.autoMergeRequest = autoMergeRequest
        self.viewerCanEnableAutoMerge = viewerCanEnableAutoMerge
        self.viewerCanDisableAutoMerge = viewerCanDisableAutoMerge
        self.viewerCanMergeAsAdmin = viewerCanMergeAsAdmin
        self.viewerCanUpdateBranch = viewerCanUpdateBranch
        self.repository = repository
        self.isMergeQueueEnabled = isMergeQueueEnabled
        self.isInMergeQueue = isInMergeQueue
    }
}

public struct CheckoutPrStatusResponsePayloadStatus: Codable, Sendable, Equatable {
    public var forge: String?
    public var projectPath: String?
    public var number: Double?
    public var url: String
    public var title: String
    public var state: String
    public var baseRefName: String
    public var headRefName: String
    public var isMerged: Bool
    public var isDraft: Bool?
    public var mergeable: String?
    public var checks: [CheckoutPrStatusResponsePayloadStatusCheck]?
    public var checksStatus: String?
    public var reviewDecision: String?
    public var repoOwner: String?
    public var repoName: String?
    public var github: CheckoutPrStatusResponsePayloadStatusGithub?
    public var forgeSpecific: JSONValue?

    public init(forge: String? = nil, projectPath: String? = nil, number: Double? = nil, url: String, title: String, state: String, baseRefName: String, headRefName: String, isMerged: Bool, isDraft: Bool? = nil, mergeable: String? = nil, checks: [CheckoutPrStatusResponsePayloadStatusCheck]? = nil, checksStatus: String? = nil, reviewDecision: String? = nil, repoOwner: String? = nil, repoName: String? = nil, github: CheckoutPrStatusResponsePayloadStatusGithub? = nil, forgeSpecific: JSONValue? = nil) {
        self.forge = forge
        self.projectPath = projectPath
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
        self.forgeSpecific = forgeSpecific
    }
}

public struct CheckoutPrStatusResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var status: CheckoutPrStatusResponsePayloadStatus?
    public var githubFeaturesEnabled: Bool
    public var authState: JSONValue?
    public var forge: String?
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, status: CheckoutPrStatusResponsePayloadStatus? = nil, githubFeaturesEnabled: Bool, authState: JSONValue? = nil, forge: String? = nil, error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.status = status
        self.githubFeaturesEnabled = githubFeaturesEnabled
        self.authState = authState
        self.forge = forge
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutPrStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout_pr_status_response"
    public var payload: CheckoutPrStatusResponsePayload

    public init(payload: CheckoutPrStatusResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutRenameBranchRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.rename_branch.request"
    public var cwd: String
    public var branch: String
    public var requestId: String

    public init(cwd: String, branch: String, requestId: String) {
        self.cwd = cwd
        self.branch = branch
        self.requestId = requestId
    }
}

public struct CheckoutRenameBranchResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var success: Bool
    public var cwd: String
    public var currentBranch: String?
    public var error: CheckoutDiffGetResponsePayloadError?

    public init(requestId: String, success: Bool, cwd: String, currentBranch: String? = nil, error: CheckoutDiffGetResponsePayloadError? = nil) {
        self.requestId = requestId
        self.success = success
        self.cwd = cwd
        self.currentBranch = currentBranch
        self.error = error
    }
}

public struct CheckoutRenameBranchResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.rename_branch.response"
    public var payload: CheckoutRenameBranchResponsePayload

    public init(payload: CheckoutRenameBranchResponsePayload) {
        self.payload = payload
    }
}

public struct CheckoutStatusUpdate: Codable, Sendable, Equatable {
    public var type: String = "checkout_status_update"
    public var payload: JSONValue

    public init(payload: JSONValue) {
        self.payload = payload
    }
}

public struct CheckoutWorktree: Codable, Sendable, Equatable {
    public var path: String
    public var branchName: String?
    public var head: String?
    public var createdAt: String
    public var containsCwd: Bool

    public init(path: String, branchName: String? = nil, head: String? = nil, createdAt: String, containsCwd: Bool) {
        self.path = path
        self.branchName = branchName
        self.head = head
        self.createdAt = createdAt
        self.containsCwd = containsCwd
    }
}

public struct CheckoutWorktreesListRequest: Codable, Sendable, Equatable {
    public var type: String = "checkout.worktrees.list.request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct CheckoutWorktreesListResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var worktrees: [CheckoutWorktree]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, worktrees: [CheckoutWorktree], error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.worktrees = worktrees
        self.error = error
        self.requestId = requestId
    }
}

public struct CheckoutWorktreesListResponse: Codable, Sendable, Equatable {
    public var type: String = "checkout.worktrees.list.response"
    public var payload: CheckoutWorktreesListResponsePayload

    public init(payload: CheckoutWorktreesListResponsePayload) {
        self.payload = payload
    }
}

public struct ClearAgentAttentionResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agentId: JSONValue
    public var agents: [AgentSnapshot]

    public init(requestId: String, agentId: JSONValue, agents: [AgentSnapshot]) {
        self.requestId = requestId
        self.agentId = agentId
        self.agents = agents
    }
}

public struct ClearAgentAttentionResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "clear_agent_attention_response"
    public var payload: ClearAgentAttentionResponseMessagePayload

    public init(payload: ClearAgentAttentionResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ClientHeartbeatMessage: Codable, Sendable, Equatable {
    public var type: String = "client_heartbeat"
    public var deviceType: String
    public var focusedAgentId: String?
    public var focusedTerminalId: String?
    public var lastActivityAt: String
    public var appVisible: Bool
    public var appVisibilityChangedAt: String?

    public init(deviceType: String, focusedAgentId: String? = nil, focusedTerminalId: String? = nil, lastActivityAt: String, appVisible: Bool, appVisibilityChangedAt: String? = nil) {
        self.deviceType = deviceType
        self.focusedAgentId = focusedAgentId
        self.focusedTerminalId = focusedTerminalId
        self.lastActivityAt = lastActivityAt
        self.appVisible = appVisible
        self.appVisibilityChangedAt = appVisibilityChangedAt
    }
}

public struct CloseItemsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "close_items_request"
    public var agentIds: [String]?
    public var terminalIds: [String]?
    public var requestId: String

    public init(agentIds: [String]? = nil, terminalIds: [String]? = nil, requestId: String) {
        self.agentIds = agentIds
        self.terminalIds = terminalIds
        self.requestId = requestId
    }
}

public struct CloseItemsResponsePayloadAgent: Codable, Sendable, Equatable {
    public var agentId: String
    public var archivedAt: String

    public init(agentId: String, archivedAt: String) {
        self.agentId = agentId
        self.archivedAt = archivedAt
    }
}

public struct CloseItemsResponsePayloadTerminal: Codable, Sendable, Equatable {
    public var terminalId: String
    public var success: Bool

    public init(terminalId: String, success: Bool) {
        self.terminalId = terminalId
        self.success = success
    }
}

public struct CloseItemsResponsePayload: Codable, Sendable, Equatable {
    public var agents: [CloseItemsResponsePayloadAgent]
    public var terminals: [CloseItemsResponsePayloadTerminal]
    public var requestId: String

    public init(agents: [CloseItemsResponsePayloadAgent], terminals: [CloseItemsResponsePayloadTerminal], requestId: String) {
        self.agents = agents
        self.terminals = terminals
        self.requestId = requestId
    }
}

public struct CloseItemsResponse: Codable, Sendable, Equatable {
    public var type: String = "close_items_response"
    public var payload: CloseItemsResponsePayload

    public init(payload: CloseItemsResponsePayload) {
        self.payload = payload
    }
}

public struct CreatePaseoWorktreeRequest: Codable, Sendable, Equatable {
    public var type: String = "create_paseo_worktree_request"
    public var cwd: String
    public var projectId: String?
    public var worktreeSlug: String?
    public var nameContext: String?
    public var attachments: JSONValue?
    public var firstAgentContext: WorkspaceCreateRequestFirstAgentContext?
    public var refName: String?
    public var action: String?
    public var checkoutSource: CreateAgentRequestMessageGitCheckoutSource?
    public var githubPrNumber: Int?
    public var requestId: String

    public init(cwd: String, projectId: String? = nil, worktreeSlug: String? = nil, nameContext: String? = nil, attachments: JSONValue? = nil, firstAgentContext: WorkspaceCreateRequestFirstAgentContext? = nil, refName: String? = nil, action: String? = nil, checkoutSource: CreateAgentRequestMessageGitCheckoutSource? = nil, githubPrNumber: Int? = nil, requestId: String) {
        self.cwd = cwd
        self.projectId = projectId
        self.worktreeSlug = worktreeSlug
        self.nameContext = nameContext
        self.attachments = attachments
        self.firstAgentContext = firstAgentContext
        self.refName = refName
        self.action = action
        self.checkoutSource = checkoutSource
        self.githubPrNumber = githubPrNumber
        self.requestId = requestId
    }
}

public struct CreatePaseoWorktreeResponsePayload: Codable, Sendable, Equatable {
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace?
    public var error: String?
    public var errorCode: String?
    public var setupTerminalId: String?
    public var setupSkippedReason: String?
    public var requestId: String

    public init(workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, error: String? = nil, errorCode: String? = nil, setupTerminalId: String? = nil, setupSkippedReason: String? = nil, requestId: String) {
        self.workspace = workspace
        self.error = error
        self.errorCode = errorCode
        self.setupTerminalId = setupTerminalId
        self.setupSkippedReason = setupSkippedReason
        self.requestId = requestId
    }
}

public struct CreatePaseoWorktreeResponse: Codable, Sendable, Equatable {
    public var type: String = "create_paseo_worktree_response"
    public var payload: CreatePaseoWorktreeResponsePayload

    public init(payload: CreatePaseoWorktreeResponsePayload) {
        self.payload = payload
    }
}

public struct CreationSubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "creation.subscribe.request"
    public var requestId: String
    public var kind: String
    public var idempotencyKey: String
    public var subscribe: Bool?

    public init(requestId: String, kind: String, idempotencyKey: String, subscribe: Bool? = nil) {
        self.requestId = requestId
        self.kind = kind
        self.idempotencyKey = idempotencyKey
        self.subscribe = subscribe
    }
}

public struct CreationSubscribeResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var snapshot: WorkspaceCreateResponsePayloadCreation?
    public var error: String?

    public init(requestId: String, subscriptionId: String? = nil, snapshot: WorkspaceCreateResponsePayloadCreation? = nil, error: String? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.snapshot = snapshot
        self.error = error
    }
}

public struct CreationSubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "creation.subscribe.response"
    public var payload: CreationSubscribeResponsePayload

    public init(payload: CreationSubscribeResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonAuthPasswordSetRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.auth.password.set.request"
    public var requestId: String
    public var password: String?
    public var currentPassword: String?

    public init(requestId: String, password: String? = nil, currentPassword: String? = nil) {
        self.requestId = requestId
        self.password = password
        self.currentPassword = currentPassword
    }
}

public struct DaemonAuthPasswordSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var passwordConfigured: Bool
    public var disconnectedSessionCount: Int

    public init(requestId: String, passwordConfigured: Bool, disconnectedSessionCount: Int) {
        self.requestId = requestId
        self.passwordConfigured = passwordConfigured
        self.disconnectedSessionCount = disconnectedSessionCount
    }
}

public struct DaemonAuthPasswordSetResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.auth.password.set.response"
    public var payload: DaemonAuthPasswordSetResponsePayload

    public init(payload: DaemonAuthPasswordSetResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonClientsChangedPayloadSession: Codable, Sendable, Equatable {
    public var sessionId: String
    public var deviceKey: String?
    public var principalId: String
    public var isCurrentSession: Bool
    public var name: String?
    public var platform: String?
    public var clientType: String
    public var appKind: String?
    public var osName: String?
    public var osVersion: String?
    public var deviceModel: String?
    public var browserName: String?
    public var appVersion: String?
    public var transport: String
    public var remoteIp: String?
    public var ipSource: String?
    public var authMethod: String?
    public var viaSessionId: String?
    public var servesHostLink: Bool?
    public var permissions: [String]
    public var connectedAt: String
    public var socketCount: Int

    public init(sessionId: String, deviceKey: String? = nil, principalId: String, isCurrentSession: Bool, name: String? = nil, platform: String? = nil, clientType: String, appKind: String? = nil, osName: String? = nil, osVersion: String? = nil, deviceModel: String? = nil, browserName: String? = nil, appVersion: String? = nil, transport: String, remoteIp: String? = nil, ipSource: String? = nil, authMethod: String? = nil, viaSessionId: String? = nil, servesHostLink: Bool? = nil, permissions: [String], connectedAt: String, socketCount: Int) {
        self.sessionId = sessionId
        self.deviceKey = deviceKey
        self.principalId = principalId
        self.isCurrentSession = isCurrentSession
        self.name = name
        self.platform = platform
        self.clientType = clientType
        self.appKind = appKind
        self.osName = osName
        self.osVersion = osVersion
        self.deviceModel = deviceModel
        self.browserName = browserName
        self.appVersion = appVersion
        self.transport = transport
        self.remoteIp = remoteIp
        self.ipSource = ipSource
        self.authMethod = authMethod
        self.viaSessionId = viaSessionId
        self.servesHostLink = servesHostLink
        self.permissions = permissions
        self.connectedAt = connectedAt
        self.socketCount = socketCount
    }
}

public struct DaemonClientsChangedPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var sessions: [DaemonClientsChangedPayloadSession]

    public init(subscriptionId: String, sessions: [DaemonClientsChangedPayloadSession]) {
        self.subscriptionId = subscriptionId
        self.sessions = sessions
    }
}

public struct DaemonClientsChanged: Codable, Sendable, Equatable {
    public var type: String = "daemon.clients.changed"
    public var payload: DaemonClientsChangedPayload

    public init(payload: DaemonClientsChangedPayload) {
        self.payload = payload
    }
}

public struct DaemonClientsListRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.clients.list.request"
    public var requestId: String
    public var observe: Bool?
    public var includeInternal: Bool?

    public init(requestId: String, observe: Bool? = nil, includeInternal: Bool? = nil) {
        self.requestId = requestId
        self.observe = observe
        self.includeInternal = includeInternal
    }
}

public struct DaemonClientsListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var sessions: [DaemonClientsChangedPayloadSession]

    public init(requestId: String, subscriptionId: String? = nil, sessions: [DaemonClientsChangedPayloadSession]) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.sessions = sessions
    }
}

public struct DaemonClientsListResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.clients.list.response"
    public var payload: DaemonClientsListResponsePayload

    public init(payload: DaemonClientsListResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonClientsSnapshot: Codable, Sendable, Equatable {
    public var sessions: [DaemonClientsChangedPayloadSession]

    public init(sessions: [DaemonClientsChangedPayloadSession]) {
        self.sessions = sessions
    }
}

public struct DaemonConfigChangedStatusPayloadConfigRelay: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var requireProtectedSecurity: Bool?

    public init(enabled: Bool, requireProtectedSecurity: Bool? = nil) {
        self.enabled = enabled
        self.requireProtectedSecurity = requireProtectedSecurity
    }
}

public struct DaemonConfigChangedStatusPayloadConfigMcp: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var injectIntoAgents: Bool

    public init(enabled: Bool? = nil, injectIntoAgents: Bool) {
        self.enabled = enabled
        self.injectIntoAgents = injectIntoAgents
    }
}

public struct DaemonConfigChangedStatusPayloadConfigToolsGroups: Codable, Sendable, Equatable {
    public var orchestration: Bool?
    public var schedules: Bool?
    public var changeRequests: Bool?
    public var browser: Bool?

    public init(orchestration: Bool? = nil, schedules: Bool? = nil, changeRequests: Bool? = nil, browser: Bool? = nil) {
        self.orchestration = orchestration
        self.schedules = schedules
        self.changeRequests = changeRequests
        self.browser = browser
    }
}

public struct DaemonConfigChangedStatusPayloadConfigTools: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var groups: DaemonConfigChangedStatusPayloadConfigToolsGroups?

    public init(enabled: Bool, groups: DaemonConfigChangedStatusPayloadConfigToolsGroups? = nil) {
        self.enabled = enabled
        self.groups = groups
    }
}

public struct DaemonConfigChangedStatusPayloadConfigCors: Codable, Sendable, Equatable {
    public var allowedOrigins: [String]

    public init(allowedOrigins: [String]) {
        self.allowedOrigins = allowedOrigins
    }
}

public struct DaemonConfigChangedStatusPayloadConfigGit: Codable, Sendable, Equatable {
    public var maxProcessesPerSecond: Int
    public var maxProcessConcurrency: Int

    public init(maxProcessesPerSecond: Int, maxProcessConcurrency: Int) {
        self.maxProcessesPerSecond = maxProcessesPerSecond
        self.maxProcessConcurrency = maxProcessConcurrency
    }
}

public struct DaemonConfigChangedStatusPayloadConfigApp: Codable, Sendable, Equatable {
    public var baseUrl: String

    public init(baseUrl: String) {
        self.baseUrl = baseUrl
    }
}

public struct DaemonConfigChangedStatusPayloadConfigUsage: Codable, Sendable, Equatable {
    public var enabled: Bool

    public init(enabled: Bool) {
        self.enabled = enabled
    }
}

public struct DaemonConfigChangedStatusPayloadConfigBrowserTools: Codable, Sendable, Equatable {
    public var enabled: Bool?

    public init(enabled: Bool? = nil) {
        self.enabled = enabled
    }
}

public struct DaemonConfigChangedStatusPayloadConfigProvidersValuePaseoTools: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var disabledTools: [String]?

    public init(enabled: Bool? = nil, disabledTools: [String]? = nil) {
        self.enabled = enabled
        self.disabledTools = disabledTools
    }
}

public struct DaemonConfigChangedStatusPayloadConfigProvidersValueAdditionalModel: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var description: String?
    public var isDefault: Bool?

    public init(id: String, label: String, description: String? = nil, isDefault: Bool? = nil) {
        self.id = id
        self.label = label
        self.description = description
        self.isDefault = isDefault
    }
}

public struct DaemonConfigChangedStatusPayloadConfigProvidersValue: Codable, Sendable, Equatable {
    public var paseoTools: DaemonConfigChangedStatusPayloadConfigProvidersValuePaseoTools?
    public var enabled: Bool?
    public var additionalModels: [DaemonConfigChangedStatusPayloadConfigProvidersValueAdditionalModel]?
    public var shownModels: [String]?

    public init(paseoTools: DaemonConfigChangedStatusPayloadConfigProvidersValuePaseoTools? = nil, enabled: Bool? = nil, additionalModels: [DaemonConfigChangedStatusPayloadConfigProvidersValueAdditionalModel]? = nil, shownModels: [String]? = nil) {
        self.paseoTools = paseoTools
        self.enabled = enabled
        self.additionalModels = additionalModels
        self.shownModels = shownModels
    }
}

public struct DaemonConfigChangedStatusPayloadConfigMetadataGenerationProvider: Codable, Sendable, Equatable {
    public var provider: String
    public var model: String?
    public var thinkingOptionId: String?

    public init(provider: String, model: String? = nil, thinkingOptionId: String? = nil) {
        self.provider = provider
        self.model = model
        self.thinkingOptionId = thinkingOptionId
    }
}

public struct DaemonConfigChangedStatusPayloadConfigMetadataGeneration: Codable, Sendable, Equatable {
    public var providers: [DaemonConfigChangedStatusPayloadConfigMetadataGenerationProvider]?
    public var instructions: String?

    public init(providers: [DaemonConfigChangedStatusPayloadConfigMetadataGenerationProvider]? = nil, instructions: String? = nil) {
        self.providers = providers
        self.instructions = instructions
    }
}

public struct DaemonConfigChangedStatusPayloadConfigTerminalProfile: Codable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var command: String
    public var args: [String]?
    public var icon: String?

    public init(id: String, name: String, command: String, args: [String]? = nil, icon: String? = nil) {
        self.id = id
        self.name = name
        self.command = command
        self.args = args
        self.icon = icon
    }
}

public struct DaemonConfigChangedStatusPayloadConfigSkills: Codable, Sendable, Equatable {
    public var selection: AgentSkillSelection?

    public init(selection: AgentSkillSelection? = nil) {
        self.selection = selection
    }
}

public struct DaemonConfigChangedStatusPayloadConfigPluginsValue: Codable, Sendable, Equatable {
    public var source: String = "directory"
    public var path: String
    public var enabled: Bool?
    public var required: Bool?

    public init(path: String, enabled: Bool? = nil, required: Bool? = nil) {
        self.path = path
        self.enabled = enabled
        self.required = required
    }
}

public struct DaemonConfigChangedStatusPayloadConfigFeaturesDictation: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var stt: JSONValue

    public init(enabled: Bool, stt: JSONValue) {
        self.enabled = enabled
        self.stt = stt
    }
}

public struct DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeLlm: Codable, Sendable, Equatable {
    public var provider: String?
    public var model: String?

    public init(provider: String? = nil, model: String? = nil) {
        self.provider = provider
        self.model = model
    }
}

public struct DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeTurnDetection: Codable, Sendable, Equatable {
    public var provider: String?

    public init(provider: String? = nil) {
        self.provider = provider
    }
}

public struct DaemonConfigChangedStatusPayloadConfigFeaturesVoiceMode: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var stt: JSONValue
    public var tts: JSONValue
    public var llm: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeLlm?
    public var turnDetection: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeTurnDetection?

    public init(enabled: Bool, stt: JSONValue, tts: JSONValue, llm: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeLlm? = nil, turnDetection: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceModeTurnDetection? = nil) {
        self.enabled = enabled
        self.stt = stt
        self.tts = tts
        self.llm = llm
        self.turnDetection = turnDetection
    }
}

public struct DaemonConfigChangedStatusPayloadConfigFeatures: Codable, Sendable, Equatable {
    public var dictation: DaemonConfigChangedStatusPayloadConfigFeaturesDictation
    public var voiceMode: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceMode

    public init(dictation: DaemonConfigChangedStatusPayloadConfigFeaturesDictation, voiceMode: DaemonConfigChangedStatusPayloadConfigFeaturesVoiceMode) {
        self.dictation = dictation
        self.voiceMode = voiceMode
    }
}

public struct DaemonConfigChangedStatusPayloadConfig: Codable, Sendable, Equatable {
    public var relay: DaemonConfigChangedStatusPayloadConfigRelay?
    public var mcp: DaemonConfigChangedStatusPayloadConfigMcp
    public var tools: DaemonConfigChangedStatusPayloadConfigTools?
    public var hostnames: JSONValue?
    public var cors: DaemonConfigChangedStatusPayloadConfigCors?
    public var trustedProxies: JSONValue?
    public var git: DaemonConfigChangedStatusPayloadConfigGit?
    public var app: DaemonConfigChangedStatusPayloadConfigApp?
    public var catalogRefreshTimeoutMs: Int?
    public var usage: DaemonConfigChangedStatusPayloadConfigUsage?
    public var browserTools: DaemonConfigChangedStatusPayloadConfigBrowserTools?
    public var providers: [String: DaemonConfigChangedStatusPayloadConfigProvidersValue]?
    public var metadataGeneration: DaemonConfigChangedStatusPayloadConfigMetadataGeneration?
    public var autoArchiveAfterMerge: Bool?
    public var enableTerminalAgentHooks: Bool?
    public var idleRuntimeCleanup: Bool?
    public var resumeOnStartup: Bool?
    public var resumePrompt: String?
    public var appendSystemPrompt: String?
    public var terminalProfiles: [DaemonConfigChangedStatusPayloadConfigTerminalProfile]?
    public var agentProfiles: [AgentProfile]?
    public var skills: DaemonConfigChangedStatusPayloadConfigSkills?
    public var pluginsEnabled: Bool?
    public var plugins: [String: DaemonConfigChangedStatusPayloadConfigPluginsValue]?
    public var features: DaemonConfigChangedStatusPayloadConfigFeatures?
    public var envOverrides: [String: String]?

    public init(relay: DaemonConfigChangedStatusPayloadConfigRelay? = nil, mcp: DaemonConfigChangedStatusPayloadConfigMcp, tools: DaemonConfigChangedStatusPayloadConfigTools? = nil, hostnames: JSONValue? = nil, cors: DaemonConfigChangedStatusPayloadConfigCors? = nil, trustedProxies: JSONValue? = nil, git: DaemonConfigChangedStatusPayloadConfigGit? = nil, app: DaemonConfigChangedStatusPayloadConfigApp? = nil, catalogRefreshTimeoutMs: Int? = nil, usage: DaemonConfigChangedStatusPayloadConfigUsage? = nil, browserTools: DaemonConfigChangedStatusPayloadConfigBrowserTools? = nil, providers: [String: DaemonConfigChangedStatusPayloadConfigProvidersValue]? = nil, metadataGeneration: DaemonConfigChangedStatusPayloadConfigMetadataGeneration? = nil, autoArchiveAfterMerge: Bool? = nil, enableTerminalAgentHooks: Bool? = nil, idleRuntimeCleanup: Bool? = nil, resumeOnStartup: Bool? = nil, resumePrompt: String? = nil, appendSystemPrompt: String? = nil, terminalProfiles: [DaemonConfigChangedStatusPayloadConfigTerminalProfile]? = nil, agentProfiles: [AgentProfile]? = nil, skills: DaemonConfigChangedStatusPayloadConfigSkills? = nil, pluginsEnabled: Bool? = nil, plugins: [String: DaemonConfigChangedStatusPayloadConfigPluginsValue]? = nil, features: DaemonConfigChangedStatusPayloadConfigFeatures? = nil, envOverrides: [String: String]? = nil) {
        self.relay = relay
        self.mcp = mcp
        self.tools = tools
        self.hostnames = hostnames
        self.cors = cors
        self.trustedProxies = trustedProxies
        self.git = git
        self.app = app
        self.catalogRefreshTimeoutMs = catalogRefreshTimeoutMs
        self.usage = usage
        self.browserTools = browserTools
        self.providers = providers
        self.metadataGeneration = metadataGeneration
        self.autoArchiveAfterMerge = autoArchiveAfterMerge
        self.enableTerminalAgentHooks = enableTerminalAgentHooks
        self.idleRuntimeCleanup = idleRuntimeCleanup
        self.resumeOnStartup = resumeOnStartup
        self.resumePrompt = resumePrompt
        self.appendSystemPrompt = appendSystemPrompt
        self.terminalProfiles = terminalProfiles
        self.agentProfiles = agentProfiles
        self.skills = skills
        self.pluginsEnabled = pluginsEnabled
        self.plugins = plugins
        self.features = features
        self.envOverrides = envOverrides
    }
}

public struct DaemonConfigChangedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "daemon_config_changed"
    public var config: DaemonConfigChangedStatusPayloadConfig

    public init(config: DaemonConfigChangedStatusPayloadConfig) {
        self.config = config
    }
}

public struct DaemonConfigReloadRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.config.reload.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct DaemonConfigReloadResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var appliedPaths: [String]
    public var restartRequiredPaths: [String]
    public var overrideControlledPaths: [String]

    public init(requestId: String, appliedPaths: [String], restartRequiredPaths: [String], overrideControlledPaths: [String]) {
        self.requestId = requestId
        self.appliedPaths = appliedPaths
        self.restartRequiredPaths = restartRequiredPaths
        self.overrideControlledPaths = overrideControlledPaths
    }
}

public struct DaemonConfigReloadResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.config.reload.response"
    public var payload: DaemonConfigReloadResponsePayload

    public init(payload: DaemonConfigReloadResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonGetStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.get_status.request"
    public var requestId: String
    public var includeProviders: Bool?
    public var forceRefresh: Bool?

    public init(requestId: String, includeProviders: Bool? = nil, forceRefresh: Bool? = nil) {
        self.requestId = requestId
        self.includeProviders = includeProviders
        self.forceRefresh = forceRefresh
    }
}

public struct DaemonGetStatusResponsePayloadTailscale: Codable, Sendable, Equatable {
    public var ip: String?
    public var address: String?
    public var state: String
    public var lockedBy: String?
    public var mainIsSocket: Bool?
    public var disconnectsCurrentConnection: Bool?

    public init(ip: String? = nil, address: String? = nil, state: String, lockedBy: String? = nil, mainIsSocket: Bool? = nil, disconnectsCurrentConnection: Bool? = nil) {
        self.ip = ip
        self.address = address
        self.state = state
        self.lockedBy = lockedBy
        self.mainIsSocket = mainIsSocket
        self.disconnectsCurrentConnection = disconnectsCurrentConnection
    }
}

public struct DaemonGetStatusResponsePayloadExtraListener: Codable, Sendable, Equatable {
    public var address: String
    public var state: String

    public init(address: String, state: String) {
        self.address = address
        self.state = state
    }
}

public struct DaemonGetStatusResponsePayloadRelay: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var endpoint: String
    public var publicEndpoint: String
    public var useTls: Bool
    public var publicUseTls: Bool

    public init(enabled: Bool, endpoint: String, publicEndpoint: String, useTls: Bool, publicUseTls: Bool) {
        self.enabled = enabled
        self.endpoint = endpoint
        self.publicEndpoint = publicEndpoint
        self.useTls = useTls
        self.publicUseTls = publicUseTls
    }
}

public struct DaemonGetStatusResponsePayloadProvider: Codable, Sendable, Equatable {
    public var provider: String
    public var available: Bool
    public var error: String?

    public init(provider: String, available: Bool, error: String? = nil) {
        self.provider = provider
        self.available = available
        self.error = error
    }
}

public struct DaemonGetStatusResponsePayloadTerminalCleanupUnconfirmedItem: Codable, Sendable, Equatable {
    public var pid: Double
    public var role: String
    public var reason: String
    public var detail: String

    public init(pid: Double, role: String, reason: String, detail: String) {
        self.pid = pid
        self.role = role
        self.reason = reason
        self.detail = detail
    }
}

public struct DaemonGetStatusResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var serverId: String
    public var version: String?
    public var pid: Double
    public var nodePath: String
    public var startedAt: String?
    public var listen: String?
    public var tailscale: DaemonGetStatusResponsePayloadTailscale?
    public var extraListeners: [DaemonGetStatusResponsePayloadExtraListener]?
    public var relay: DaemonGetStatusResponsePayloadRelay?
    public var providers: [DaemonGetStatusResponsePayloadProvider]
    public var terminalCleanupUnconfirmed: [DaemonGetStatusResponsePayloadTerminalCleanupUnconfirmedItem]?
    public var terminalsUnavailable: String?
    public var passwordConfigured: Bool?
    public var passwordManagedByEnv: Bool?

    public init(requestId: String, serverId: String, version: String? = nil, pid: Double, nodePath: String, startedAt: String? = nil, listen: String? = nil, tailscale: DaemonGetStatusResponsePayloadTailscale? = nil, extraListeners: [DaemonGetStatusResponsePayloadExtraListener]? = nil, relay: DaemonGetStatusResponsePayloadRelay? = nil, providers: [DaemonGetStatusResponsePayloadProvider], terminalCleanupUnconfirmed: [DaemonGetStatusResponsePayloadTerminalCleanupUnconfirmedItem]? = nil, terminalsUnavailable: String? = nil, passwordConfigured: Bool? = nil, passwordManagedByEnv: Bool? = nil) {
        self.requestId = requestId
        self.serverId = serverId
        self.version = version
        self.pid = pid
        self.nodePath = nodePath
        self.startedAt = startedAt
        self.listen = listen
        self.tailscale = tailscale
        self.extraListeners = extraListeners
        self.relay = relay
        self.providers = providers
        self.terminalCleanupUnconfirmed = terminalCleanupUnconfirmed
        self.terminalsUnavailable = terminalsUnavailable
        self.passwordConfigured = passwordConfigured
        self.passwordManagedByEnv = passwordManagedByEnv
    }
}

public struct DaemonGetStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.get_status.response"
    public var payload: DaemonGetStatusResponsePayload

    public init(payload: DaemonGetStatusResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonTailscaleSetRequest: Codable, Sendable, Equatable {
    public var type: String = "daemon.tailscale.set.request"
    public var requestId: String
    public var enabled: Bool
    public var confirmed: Bool?

    public init(requestId: String, enabled: Bool, confirmed: Bool? = nil) {
        self.requestId = requestId
        self.enabled = enabled
        self.confirmed = confirmed
    }
}

public struct DaemonTailscaleSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var confirmationRequired: Bool
    public var tailscale: DaemonGetStatusResponsePayloadTailscale
    public var extraListeners: [DaemonGetStatusResponsePayloadExtraListener]

    public init(requestId: String, confirmationRequired: Bool, tailscale: DaemonGetStatusResponsePayloadTailscale, extraListeners: [DaemonGetStatusResponsePayloadExtraListener]) {
        self.requestId = requestId
        self.confirmationRequired = confirmationRequired
        self.tailscale = tailscale
        self.extraListeners = extraListeners
    }
}

public struct DaemonTailscaleSetResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.tailscale.set.response"
    public var payload: DaemonTailscaleSetResponsePayload

    public init(payload: DaemonTailscaleSetResponsePayload) {
        self.payload = payload
    }
}

public struct DaemonUpdateProgressMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var phase: String

    public init(requestId: String, phase: String) {
        self.requestId = requestId
        self.phase = phase
    }
}

public struct DaemonUpdateProgressMessage: Codable, Sendable, Equatable {
    public var type: String = "daemon.update.progress"
    public var payload: DaemonUpdateProgressMessagePayload

    public init(payload: DaemonUpdateProgressMessagePayload) {
        self.payload = payload
    }
}

public struct DaemonUpdateRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "daemon.update.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct DaemonUpdateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var success: Bool
    public var error: String?
    public var previousVersion: String?
    public var newVersion: String?

    public init(requestId: String, success: Bool, error: String? = nil, previousVersion: String? = nil, newVersion: String? = nil) {
        self.requestId = requestId
        self.success = success
        self.error = error
        self.previousVersion = previousVersion
        self.newVersion = newVersion
    }
}

public struct DaemonUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "daemon.update.response"
    public var payload: DaemonUpdateResponsePayload

    public init(payload: DaemonUpdateResponsePayload) {
        self.payload = payload
    }
}

public struct DiagnosticsRequest: Codable, Sendable, Equatable {
    public var type: String = "diagnostics.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct DiagnosticsResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var diagnostic: String

    public init(requestId: String, diagnostic: String) {
        self.requestId = requestId
        self.diagnostic = diagnostic
    }
}

public struct DiagnosticsResponse: Codable, Sendable, Equatable {
    public var type: String = "diagnostics.response"
    public var payload: DiagnosticsResponsePayload

    public init(payload: DiagnosticsResponsePayload) {
        self.payload = payload
    }
}

public struct DictationStreamAckMessagePayload: Codable, Sendable, Equatable {
    public var dictationId: String
    public var ackSeq: Int

    public init(dictationId: String, ackSeq: Int) {
        self.dictationId = dictationId
        self.ackSeq = ackSeq
    }
}

public struct DictationStreamAckMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_ack"
    public var payload: DictationStreamAckMessagePayload

    public init(payload: DictationStreamAckMessagePayload) {
        self.payload = payload
    }
}

public struct DictationStreamCancelMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_cancel"
    public var dictationId: String

    public init(dictationId: String) {
        self.dictationId = dictationId
    }
}

public struct DictationStreamChunkMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_chunk"
    public var dictationId: String
    public var seq: Int
    public var audio: String
    public var format: String

    public init(dictationId: String, seq: Int, audio: String, format: String) {
        self.dictationId = dictationId
        self.seq = seq
        self.audio = audio
        self.format = format
    }
}

public struct DictationStreamErrorMessagePayload: Codable, Sendable, Equatable {
    public var dictationId: String
    public var error: String
    public var retryable: Bool
    public var reasonCode: String?
    public var missingModelIds: [String]?
    public var debugRecordingPath: String?

    public init(dictationId: String, error: String, retryable: Bool, reasonCode: String? = nil, missingModelIds: [String]? = nil, debugRecordingPath: String? = nil) {
        self.dictationId = dictationId
        self.error = error
        self.retryable = retryable
        self.reasonCode = reasonCode
        self.missingModelIds = missingModelIds
        self.debugRecordingPath = debugRecordingPath
    }
}

public struct DictationStreamErrorMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_error"
    public var payload: DictationStreamErrorMessagePayload

    public init(payload: DictationStreamErrorMessagePayload) {
        self.payload = payload
    }
}

public struct DictationStreamFinalMessagePayload: Codable, Sendable, Equatable {
    public var dictationId: String
    public var text: String
    public var debugRecordingPath: String?

    public init(dictationId: String, text: String, debugRecordingPath: String? = nil) {
        self.dictationId = dictationId
        self.text = text
        self.debugRecordingPath = debugRecordingPath
    }
}

public struct DictationStreamFinalMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_final"
    public var payload: DictationStreamFinalMessagePayload

    public init(payload: DictationStreamFinalMessagePayload) {
        self.payload = payload
    }
}

public struct DictationStreamFinishAcceptedMessagePayload: Codable, Sendable, Equatable {
    public var dictationId: String
    public var timeoutMs: Int

    public init(dictationId: String, timeoutMs: Int) {
        self.dictationId = dictationId
        self.timeoutMs = timeoutMs
    }
}

public struct DictationStreamFinishAcceptedMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_finish_accepted"
    public var payload: DictationStreamFinishAcceptedMessagePayload

    public init(payload: DictationStreamFinishAcceptedMessagePayload) {
        self.payload = payload
    }
}

public struct DictationStreamFinishMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_finish"
    public var dictationId: String
    public var finalSeq: Int

    public init(dictationId: String, finalSeq: Int) {
        self.dictationId = dictationId
        self.finalSeq = finalSeq
    }
}

public struct DictationStreamPartialMessagePayload: Codable, Sendable, Equatable {
    public var dictationId: String
    public var text: String

    public init(dictationId: String, text: String) {
        self.dictationId = dictationId
        self.text = text
    }
}

public struct DictationStreamPartialMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_partial"
    public var payload: DictationStreamPartialMessagePayload

    public init(payload: DictationStreamPartialMessagePayload) {
        self.payload = payload
    }
}

public struct DictationStreamStartMessage: Codable, Sendable, Equatable {
    public var type: String = "dictation_stream_start"
    public var dictationId: String
    public var format: String

    public init(dictationId: String, format: String) {
        self.dictationId = dictationId
        self.format = format
    }
}

public struct DiffEndpointRev: Codable, Sendable, Equatable {
    public var kind: String = "rev"
    public var rev: String

    public init(rev: String) {
        self.rev = rev
    }
}

public struct DiffEndpointIndex: Codable, Sendable, Equatable {
    public var kind: String = "index"

    public init() {
    }
}

public struct DiffEndpointWorktree: Codable, Sendable, Equatable {
    public var kind: String = "worktree"

    public init() {
    }
}

public struct DiffEndpointEmpty: Codable, Sendable, Equatable {
    public var kind: String = "empty"

    public init() {
    }
}

public enum DiffEndpoint: Codable, Sendable, Equatable {
    case rev(DiffEndpointRev)
    case index(DiffEndpointIndex)
    case worktree(DiffEndpointWorktree)
    case empty(DiffEndpointEmpty)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "rev":
            if let v = try? DiffEndpointRev(from: decoder) { self = .rev(v) } else { self = .unrecognized(raw) }
        case "index":
            if let v = try? DiffEndpointIndex(from: decoder) { self = .index(v) } else { self = .unrecognized(raw) }
        case "worktree":
            if let v = try? DiffEndpointWorktree(from: decoder) { self = .worktree(v) } else { self = .unrecognized(raw) }
        case "empty":
            if let v = try? DiffEndpointEmpty(from: decoder) { self = .empty(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .rev(let v): try v.encode(to: encoder)
        case .index(let v): try v.encode(to: encoder)
        case .worktree(let v): try v.encode(to: encoder)
        case .empty(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct DiffError: Codable, Sendable, Equatable {
    public var code: String
    public var message: String

    public init(code: String, message: String) {
        self.code = code
        self.message = message
    }
}

public struct DiffSubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "diff.subscribe.request"
    public var requestId: String
    public var cwd: String
    public var base: DiffEndpoint
    public var head: DiffEndpoint
    public var mergeBase: Bool?
    public var ignoreWhitespace: Bool?
    public var highlight: Bool?

    public init(requestId: String, cwd: String, base: DiffEndpoint, head: DiffEndpoint, mergeBase: Bool? = nil, ignoreWhitespace: Bool? = nil, highlight: Bool? = nil) {
        self.requestId = requestId
        self.cwd = cwd
        self.base = base
        self.head = head
        self.mergeBase = mergeBase
        self.ignoreWhitespace = ignoreWhitespace
        self.highlight = highlight
    }
}

public struct DiffSubscribeResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String
    public var slot: Int
    public var error: DiffError?

    public init(requestId: String, subscriptionId: String, slot: Int, error: DiffError? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.slot = slot
        self.error = error
    }
}

public struct DiffSubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "diff.subscribe.response"
    public var payload: DiffSubscribeResponsePayload

    public init(payload: DiffSubscribeResponsePayload) {
        self.payload = payload
    }
}

public struct DiffUnsubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "diff.unsubscribe.request"
    public var subscriptionId: String

    public init(subscriptionId: String) {
        self.subscriptionId = subscriptionId
    }
}

public struct FetchAgentHistoryRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agent_history_request"
    public var requestId: String
    public var filter: FetchAgentsRequestMessageFilter?
    public var search: String?
    public var sort: [FetchAgentsRequestMessageSortItem]?
    public var page: FetchAgentsRequestMessagePage?

    public init(requestId: String, filter: FetchAgentsRequestMessageFilter? = nil, search: String? = nil, sort: [FetchAgentsRequestMessageSortItem]? = nil, page: FetchAgentsRequestMessagePage? = nil) {
        self.requestId = requestId
        self.filter = filter
        self.search = search
        self.sort = sort
        self.page = page
    }
}

public struct FetchAgentHistoryResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var entries: [AgentEntry]
    public var pageInfo: FetchAgentsResponseMessagePayloadPageInfo
    public var searchTruncated: Bool?

    public init(requestId: String, entries: [AgentEntry], pageInfo: FetchAgentsResponseMessagePayloadPageInfo, searchTruncated: Bool? = nil) {
        self.requestId = requestId
        self.entries = entries
        self.pageInfo = pageInfo
        self.searchTruncated = searchTruncated
    }
}

public struct FetchAgentHistoryResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agent_history_response"
    public var payload: FetchAgentHistoryResponseMessagePayload

    public init(payload: FetchAgentHistoryResponseMessagePayload) {
        self.payload = payload
    }
}

public struct FetchAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agent_request"
    public var requestId: String
    public var agentId: String

    public init(requestId: String, agentId: String) {
        self.requestId = requestId
        self.agentId = agentId
    }
}

public struct FetchAgentResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var agent: AgentSnapshot?
    public var project: AgentEntryProject?
    public var error: String?

    public init(requestId: String, agent: AgentSnapshot? = nil, project: AgentEntryProject? = nil, error: String? = nil) {
        self.requestId = requestId
        self.agent = agent
        self.project = project
        self.error = error
    }
}

public struct FetchAgentResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_agent_response"
    public var payload: FetchAgentResponseMessagePayload

    public init(payload: FetchAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct FetchWorkspaceRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_workspace_request"
    public var requestId: String
    public var workspaceId: String

    public init(requestId: String, workspaceId: String) {
        self.requestId = requestId
        self.workspaceId = workspaceId
    }
}

public struct FetchWorkspaceResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace?
    public var error: String?

    public init(requestId: String, workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspace = workspace
        self.error = error
    }
}

public struct FetchWorkspaceResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_workspace_response"
    public var payload: FetchWorkspaceResponseMessagePayload

    public init(payload: FetchWorkspaceResponseMessagePayload) {
        self.payload = payload
    }
}

public struct FetchWorkspacesRequestMessageFilter: Codable, Sendable, Equatable {
    public var query: String?
    public var projectId: String?
    public var cwd: String?
    public var idPrefix: String?
    public var includeInternal: Bool?
    public var includeBackground: Bool?

    public init(query: String? = nil, projectId: String? = nil, cwd: String? = nil, idPrefix: String? = nil, includeInternal: Bool? = nil, includeBackground: Bool? = nil) {
        self.query = query
        self.projectId = projectId
        self.cwd = cwd
        self.idPrefix = idPrefix
        self.includeInternal = includeInternal
        self.includeBackground = includeBackground
    }
}

public struct FetchWorkspacesRequestMessageSortItem: Codable, Sendable, Equatable {
    public var key: String
    public var direction: String

    public init(key: String, direction: String) {
        self.key = key
        self.direction = direction
    }
}

public struct FetchWorkspacesRequestMessage: Codable, Sendable, Equatable {
    public var includeBackground: Bool?
    public var type: String = "fetch_workspaces_request"
    public var requestId: String
    public var filter: FetchWorkspacesRequestMessageFilter?
    public var sort: [FetchWorkspacesRequestMessageSortItem]?
    public var page: FetchAgentsRequestMessagePage?
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: FetchAgentsRequestMessageSync?

    public init(includeBackground: Bool? = nil, requestId: String, filter: FetchWorkspacesRequestMessageFilter? = nil, sort: [FetchWorkspacesRequestMessageSortItem]? = nil, page: FetchAgentsRequestMessagePage? = nil, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: FetchAgentsRequestMessageSync? = nil) {
        self.includeBackground = includeBackground
        self.requestId = requestId
        self.filter = filter
        self.sort = sort
        self.page = page
        self.subscribe = subscribe
        self.sync = sync
    }
}

public struct FetchWorkspacesResponseMessagePayloadEmptyProject: Codable, Sendable, Equatable {
    public var projectId: String
    public var projectKey: String?
    public var projectDisplayName: String
    public var projectCustomName: String?
    public var projectCustomIconRevision: String?
    public var projectIconRevision: String?
    public var projectRootPath: String
    public var projectKind: String
    public var syncSeq: Int?

    public init(projectId: String, projectKey: String? = nil, projectDisplayName: String, projectCustomName: String? = nil, projectCustomIconRevision: String? = nil, projectIconRevision: String? = nil, projectRootPath: String, projectKind: String, syncSeq: Int? = nil) {
        self.projectId = projectId
        self.projectKey = projectKey
        self.projectDisplayName = projectDisplayName
        self.projectCustomName = projectCustomName
        self.projectCustomIconRevision = projectCustomIconRevision
        self.projectIconRevision = projectIconRevision
        self.projectRootPath = projectRootPath
        self.projectKind = projectKind
        self.syncSeq = syncSeq
    }
}

public struct FetchWorkspacesResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var entries: [WorkspaceCreateResponsePayloadCreationWorkspace]
    public var emptyProjects: [FetchWorkspacesResponseMessagePayloadEmptyProject]?
    public var pageInfo: FetchAgentsResponseMessagePayloadPageInfo
    public var sync: FetchAgentsResponseMessagePayloadSync?

    public init(requestId: String, subscriptionId: String? = nil, entries: [WorkspaceCreateResponsePayloadCreationWorkspace], emptyProjects: [FetchWorkspacesResponseMessagePayloadEmptyProject]? = nil, pageInfo: FetchAgentsResponseMessagePayloadPageInfo, sync: FetchAgentsResponseMessagePayloadSync? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.entries = entries
        self.emptyProjects = emptyProjects
        self.pageInfo = pageInfo
        self.sync = sync
    }
}

public struct FetchWorkspacesResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "fetch_workspaces_response"
    public var payload: FetchWorkspacesResponseMessagePayload

    public init(payload: FetchWorkspacesResponseMessagePayload) {
        self.payload = payload
    }
}

public struct FileDownloadTokenRequest: Codable, Sendable, Equatable {
    public var type: String = "file_download_token_request"
    public var cwd: String
    public var path: String
    public var requestId: String

    public init(cwd: String, path: String, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.requestId = requestId
    }
}

public struct FileDownloadTokenResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var path: String
    public var token: String?
    public var fileName: String?
    public var mimeType: String?
    public var size: Double?
    public var error: String?
    public var requestId: String

    public init(cwd: String, path: String, token: String? = nil, fileName: String? = nil, mimeType: String? = nil, size: Double? = nil, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.token = token
        self.fileName = fileName
        self.mimeType = mimeType
        self.size = size
        self.error = error
        self.requestId = requestId
    }
}

public struct FileDownloadTokenResponse: Codable, Sendable, Equatable {
    public var type: String = "file_download_token_response"
    public var payload: FileDownloadTokenResponsePayload

    public init(payload: FileDownloadTokenResponsePayload) {
        self.payload = payload
    }
}

public struct FileEntryCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.create.request"
    public var cwd: String
    public var parentPath: String
    public var name: String
    public var kind: String
    public var requestId: String

    public init(cwd: String, parentPath: String, name: String, kind: String, requestId: String) {
        self.cwd = cwd
        self.parentPath = parentPath
        self.name = name
        self.kind = kind
        self.requestId = requestId
    }
}

public struct FileEntryCreateResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var parentPath: String
    public var path: String?
    public var success: Bool
    public var error: String?
    public var requestId: String

    public init(cwd: String, parentPath: String, path: String? = nil, success: Bool, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.parentPath = parentPath
        self.path = path
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct FileEntryCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.create.response"
    public var payload: FileEntryCreateResponsePayload

    public init(payload: FileEntryCreateResponsePayload) {
        self.payload = payload
    }
}

public struct FileEntryDeleteRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.delete.request"
    public var cwd: String
    public var path: String
    public var requestId: String

    public init(cwd: String, path: String, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.requestId = requestId
    }
}

public struct FileEntryDeleteResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var path: String
    public var success: Bool
    public var error: String?
    public var requestId: String

    public init(cwd: String, path: String, success: Bool, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct FileEntryDeleteResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.delete.response"
    public var payload: FileEntryDeleteResponsePayload

    public init(payload: FileEntryDeleteResponsePayload) {
        self.payload = payload
    }
}

public struct FileEntryDuplicateRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.duplicate.request"
    public var cwd: String
    public var path: String
    public var requestId: String

    public init(cwd: String, path: String, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.requestId = requestId
    }
}

public struct FileEntryDuplicateResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var path: String
    public var duplicatedPath: String?
    public var success: Bool
    public var error: String?
    public var requestId: String

    public init(cwd: String, path: String, duplicatedPath: String? = nil, success: Bool, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.duplicatedPath = duplicatedPath
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct FileEntryDuplicateResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.duplicate.response"
    public var payload: FileEntryDuplicateResponsePayload

    public init(payload: FileEntryDuplicateResponsePayload) {
        self.payload = payload
    }
}

public struct FileEntryRenameRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.rename.request"
    public var cwd: String
    public var path: String
    public var name: String
    public var requestId: String

    public init(cwd: String, path: String, name: String, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.name = name
        self.requestId = requestId
    }
}

public struct FileEntryRenameResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var path: String
    public var renamedPath: String?
    public var success: Bool
    public var error: String?
    public var requestId: String

    public init(cwd: String, path: String, renamedPath: String? = nil, success: Bool, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.renamedPath = renamedPath
        self.success = success
        self.error = error
        self.requestId = requestId
    }
}

public struct FileEntryRenameResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.entry.rename.response"
    public var payload: FileEntryRenameResponsePayload

    public init(payload: FileEntryRenameResponsePayload) {
        self.payload = payload
    }
}

public struct FileSubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.file.subscribe.request"
    public var cwd: String
    public var path: String
    public var subscriptionId: String?
    public var requestId: String

    public init(cwd: String, path: String, subscriptionId: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.subscriptionId = subscriptionId
        self.requestId = requestId
    }
}

public struct FileSubscribeResponsePayloadInitialReady: Codable, Sendable, Equatable {
    public var status: String = "ready"
    public var cwd: String
    public var path: String
    public var size: Int
    public var modifiedAt: String
    public var revision: String?
    public var kind: String?
    public var mimeType: String?

    public init(cwd: String, path: String, size: Int, modifiedAt: String, revision: String? = nil, kind: String? = nil, mimeType: String? = nil) {
        self.cwd = cwd
        self.path = path
        self.size = size
        self.modifiedAt = modifiedAt
        self.revision = revision
        self.kind = kind
        self.mimeType = mimeType
    }
}

public struct FileSubscribeResponsePayloadInitialMissing: Codable, Sendable, Equatable {
    public var status: String = "missing"
    public var cwd: String
    public var path: String

    public init(cwd: String, path: String) {
        self.cwd = cwd
        self.path = path
    }
}

public struct FileSubscribeResponsePayloadInitialError: Codable, Sendable, Equatable {
    public var status: String = "error"
    public var cwd: String
    public var path: String
    public var error: String

    public init(cwd: String, path: String, error: String) {
        self.cwd = cwd
        self.path = path
        self.error = error
    }
}

public enum FileSubscribeResponsePayloadInitial: Codable, Sendable, Equatable {
    case ready(FileSubscribeResponsePayloadInitialReady)
    case missing(FileSubscribeResponsePayloadInitialMissing)
    case error(FileSubscribeResponsePayloadInitialError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "ready":
            if let v = try? FileSubscribeResponsePayloadInitialReady(from: decoder) { self = .ready(v) } else { self = .unrecognized(raw) }
        case "missing":
            if let v = try? FileSubscribeResponsePayloadInitialMissing(from: decoder) { self = .missing(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? FileSubscribeResponsePayloadInitialError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .ready(let v): try v.encode(to: encoder)
        case .missing(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct FileSubscribeResponsePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var initial: FileSubscribeResponsePayloadInitial
    public var requestId: String

    public init(subscriptionId: String, initial: FileSubscribeResponsePayloadInitial, requestId: String) {
        self.subscriptionId = subscriptionId
        self.initial = initial
        self.requestId = requestId
    }
}

public struct FileSubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.file.subscribe.response"
    public var payload: FileSubscribeResponsePayload

    public init(payload: FileSubscribeResponsePayload) {
        self.payload = payload
    }
}

public struct FileUnsubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.file.unsubscribe.request"
    public var subscriptionId: String
    public var requestId: String

    public init(subscriptionId: String, requestId: String) {
        self.subscriptionId = subscriptionId
        self.requestId = requestId
    }
}

public struct FileUnsubscribeResponsePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var requestId: String

    public init(subscriptionId: String, requestId: String) {
        self.subscriptionId = subscriptionId
        self.requestId = requestId
    }
}

public struct FileUnsubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.file.unsubscribe.response"
    public var payload: FileUnsubscribeResponsePayload

    public init(payload: FileUnsubscribeResponsePayload) {
        self.payload = payload
    }
}

public struct FileUpdatePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var version: FileSubscribeResponsePayloadInitial

    public init(subscriptionId: String, version: FileSubscribeResponsePayloadInitial) {
        self.subscriptionId = subscriptionId
        self.version = version
    }
}

public struct FileUpdate: Codable, Sendable, Equatable {
    public var type: String = "fs.file.update"
    public var payload: FileUpdatePayload

    public init(payload: FileUpdatePayload) {
        self.payload = payload
    }
}

public struct FileWriteRequest: Codable, Sendable, Equatable {
    public var type: String = "fs.file.write.request"
    public var cwd: String
    public var path: String
    public var content: String
    public var contentEncoding: String?
    public var expectedModifiedAt: String
    public var expectedRevision: String?
    public var requestId: String

    public init(cwd: String, path: String, content: String, contentEncoding: String? = nil, expectedModifiedAt: String, expectedRevision: String? = nil, requestId: String) {
        self.cwd = cwd
        self.path = path
        self.content = content
        self.contentEncoding = contentEncoding
        self.expectedModifiedAt = expectedModifiedAt
        self.expectedRevision = expectedRevision
        self.requestId = requestId
    }
}

public struct FileWriteResponsePayloadResultWritten: Codable, Sendable, Equatable {
    public var status: String = "written"
    public var modifiedAt: String
    public var size: Double
    public var revision: String?

    public init(modifiedAt: String, size: Double, revision: String? = nil) {
        self.modifiedAt = modifiedAt
        self.size = size
        self.revision = revision
    }
}

public struct FileWriteResponsePayloadResultConflict: Codable, Sendable, Equatable {
    public var status: String = "conflict"
    public var version: FileSubscribeResponsePayloadInitial

    public init(version: FileSubscribeResponsePayloadInitial) {
        self.version = version
    }
}

public struct FileWriteResponsePayloadResultError: Codable, Sendable, Equatable {
    public var status: String = "error"
    public var error: String

    public init(error: String) {
        self.error = error
    }
}

public enum FileWriteResponsePayloadResult: Codable, Sendable, Equatable {
    case written(FileWriteResponsePayloadResultWritten)
    case conflict(FileWriteResponsePayloadResultConflict)
    case error(FileWriteResponsePayloadResultError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "written":
            if let v = try? FileWriteResponsePayloadResultWritten(from: decoder) { self = .written(v) } else { self = .unrecognized(raw) }
        case "conflict":
            if let v = try? FileWriteResponsePayloadResultConflict(from: decoder) { self = .conflict(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? FileWriteResponsePayloadResultError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .written(let v): try v.encode(to: encoder)
        case .conflict(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct FileWriteResponsePayload: Codable, Sendable, Equatable {
    public var result: FileWriteResponsePayloadResult
    public var requestId: String

    public init(result: FileWriteResponsePayloadResult, requestId: String) {
        self.result = result
        self.requestId = requestId
    }
}

public struct FileWriteResponse: Codable, Sendable, Equatable {
    public var type: String = "fs.file.write.response"
    public var payload: FileWriteResponsePayload

    public init(payload: FileWriteResponsePayload) {
        self.payload = payload
    }
}

public struct ForgeSearchItem: Codable, Sendable, Equatable {
    public var kind: String
    public var forge: String?
    public var number: Double
    public var title: String
    public var url: String
    public var state: String
    public var body: String?
    public var labels: [String]
    public var projectPath: String?
    public var baseRefName: String?
    public var headRefName: String?
    public var updatedAt: String?

    public init(kind: String, forge: String? = nil, number: Double, title: String, url: String, state: String, body: String? = nil, labels: [String], projectPath: String? = nil, baseRefName: String? = nil, headRefName: String? = nil, updatedAt: String? = nil) {
        self.kind = kind
        self.forge = forge
        self.number = number
        self.title = title
        self.url = url
        self.state = state
        self.body = body
        self.labels = labels
        self.projectPath = projectPath
        self.baseRefName = baseRefName
        self.headRefName = headRefName
        self.updatedAt = updatedAt
    }
}

public struct ForgeSearchRequest: Codable, Sendable, Equatable {
    public var type: String = "forge.search.request"
    public var cwd: String
    public var query: String
    public var limit: Int?
    public var kinds: [String]?
    public var requestId: String

    public init(cwd: String, query: String, limit: Int? = nil, kinds: [String]? = nil, requestId: String) {
        self.cwd = cwd
        self.query = query
        self.limit = limit
        self.kinds = kinds
        self.requestId = requestId
    }
}

public struct ForgeSearchResponsePayload: Codable, Sendable, Equatable {
    public var items: [JSONValue]
    public var authState: JSONValue?
    public var error: String?
    public var requestId: String

    public init(items: [JSONValue], authState: JSONValue? = nil, error: String? = nil, requestId: String) {
        self.items = items
        self.authState = authState
        self.error = error
        self.requestId = requestId
    }
}

public struct ForgeSearchResponse: Codable, Sendable, Equatable {
    public var type: String = "forge.search.response"
    public var payload: ForgeSearchResponsePayload

    public init(payload: ForgeSearchResponsePayload) {
        self.payload = payload
    }
}

public struct GetDaemonConfigRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "get_daemon_config_request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct GetDaemonConfigResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var config: DaemonConfigChangedStatusPayloadConfig

    public init(requestId: String, config: DaemonConfigChangedStatusPayloadConfig) {
        self.requestId = requestId
        self.config = config
    }
}

public struct GetDaemonConfigResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "get_daemon_config_response"
    public var payload: GetDaemonConfigResponseMessagePayload

    public init(payload: GetDaemonConfigResponseMessagePayload) {
        self.payload = payload
    }
}

public struct GitHubSearchItem: Codable, Sendable, Equatable {
    public var kind: String
    public var forge: String?
    public var number: Double
    public var title: String
    public var url: String
    public var state: String
    public var body: String?
    public var labels: [String]
    public var projectPath: String?
    public var baseRefName: String?
    public var headRefName: String?
    public var updatedAt: String?

    public init(kind: String, forge: String? = nil, number: Double, title: String, url: String, state: String, body: String? = nil, labels: [String], projectPath: String? = nil, baseRefName: String? = nil, headRefName: String? = nil, updatedAt: String? = nil) {
        self.kind = kind
        self.forge = forge
        self.number = number
        self.title = title
        self.url = url
        self.state = state
        self.body = body
        self.labels = labels
        self.projectPath = projectPath
        self.baseRefName = baseRefName
        self.headRefName = headRefName
        self.updatedAt = updatedAt
    }
}

public struct GitHubSearchRequest: Codable, Sendable, Equatable {
    public var type: String = "github_search_request"
    public var cwd: String
    public var query: String
    public var limit: Int?
    public var kinds: [String]?
    public var requestId: String

    public init(cwd: String, query: String, limit: Int? = nil, kinds: [String]? = nil, requestId: String) {
        self.cwd = cwd
        self.query = query
        self.limit = limit
        self.kinds = kinds
        self.requestId = requestId
    }
}

public struct GitHubSearchResponsePayload: Codable, Sendable, Equatable {
    public var items: [JSONValue]
    public var featuresEnabled: Bool?
    public var authState: JSONValue?
    public var githubFeaturesEnabled: Bool?
    public var error: String?
    public var requestId: String

    public init(items: [JSONValue], featuresEnabled: Bool? = nil, authState: JSONValue? = nil, githubFeaturesEnabled: Bool? = nil, error: String? = nil, requestId: String) {
        self.items = items
        self.featuresEnabled = featuresEnabled
        self.authState = authState
        self.githubFeaturesEnabled = githubFeaturesEnabled
        self.error = error
        self.requestId = requestId
    }
}

public struct GitHubSearchResponse: Codable, Sendable, Equatable {
    public var type: String = "github_search_response"
    public var payload: GitHubSearchResponsePayload

    public init(payload: GitHubSearchResponsePayload) {
        self.payload = payload
    }
}

public struct GithubRepository: Codable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var nameWithOwner: String
    public var description: String?
    public var visibility: String
    public var updatedAt: String
    public var cloneUrl: String

    public init(id: String, name: String, nameWithOwner: String, description: String? = nil, visibility: String, updatedAt: String, cloneUrl: String) {
        self.id = id
        self.name = name
        self.nameWithOwner = nameWithOwner
        self.description = description
        self.visibility = visibility
        self.updatedAt = updatedAt
        self.cloneUrl = cloneUrl
    }
}

public struct HubExecutionAgentCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.create.request"
    public var requestId: String
    public var executionId: String
    public var provider: String
    public var cwd: String
    public var prompt: String
    public var workspaceId: String?
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var providerOptions: [String: JSONValue]?
    public var toolPolicy: CreateAgentRequestMessageConfigToolPolicy?
    public var env: [String: String]?
    public var mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]?
    public var worktree: CreateAgentRequestMessageWorktree?

    public init(requestId: String, executionId: String, provider: String, cwd: String, prompt: String, workspaceId: String? = nil, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, providerOptions: [String: JSONValue]? = nil, toolPolicy: CreateAgentRequestMessageConfigToolPolicy? = nil, env: [String: String]? = nil, mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]? = nil, worktree: CreateAgentRequestMessageWorktree? = nil) {
        self.requestId = requestId
        self.executionId = executionId
        self.provider = provider
        self.cwd = cwd
        self.prompt = prompt
        self.workspaceId = workspaceId
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.featureValues = featureValues
        self.providerOptions = providerOptions
        self.toolPolicy = toolPolicy
        self.env = env
        self.mcpServers = mcpServers
        self.worktree = worktree
    }
}

public struct HubExecutionAgentCreateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var executionId: String
    public var agentId: String?
    public var agent: AgentSnapshot?
    public var success: Bool
    public var toolPolicyApplied: Bool?
    public var error: JSONValue?

    public init(requestId: String, executionId: String, agentId: String? = nil, agent: AgentSnapshot? = nil, success: Bool, toolPolicyApplied: Bool? = nil, error: JSONValue? = nil) {
        self.requestId = requestId
        self.executionId = executionId
        self.agentId = agentId
        self.agent = agent
        self.success = success
        self.toolPolicyApplied = toolPolicyApplied
        self.error = error
    }
}

public struct HubExecutionAgentCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.create.response"
    public var payload: HubExecutionAgentCreateResponsePayload

    public init(payload: HubExecutionAgentCreateResponsePayload) {
        self.payload = payload
    }
}

public struct HubExecutionAgentStreamPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var executionId: String
    public var agentId: String
    public var event: StreamEvent

    public init(subscriptionId: String? = nil, executionId: String, agentId: String, event: StreamEvent) {
        self.subscriptionId = subscriptionId
        self.executionId = executionId
        self.agentId = agentId
        self.event = event
    }
}

public struct HubExecutionAgentStream: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.stream"
    public var payload: HubExecutionAgentStreamPayload

    public init(payload: HubExecutionAgentStreamPayload) {
        self.payload = payload
    }
}

public struct HubExecutionAgentUpdatePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var executionId: String
    public var agentId: String
    public var agent: AgentSnapshot

    public init(subscriptionId: String? = nil, executionId: String, agentId: String, agent: AgentSnapshot) {
        self.subscriptionId = subscriptionId
        self.executionId = executionId
        self.agentId = agentId
        self.agent = agent
    }
}

public struct HubExecutionAgentUpdate: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.update"
    public var payload: HubExecutionAgentUpdatePayload

    public init(payload: HubExecutionAgentUpdatePayload) {
        self.payload = payload
    }
}

public struct HubExecutionAgentValidateRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.validate.request"
    public var requestId: String
    public var provider: String
    public var cwd: String?
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var providerOptions: [String: JSONValue]?

    public init(requestId: String, provider: String, cwd: String? = nil, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, providerOptions: [String: JSONValue]? = nil) {
        self.requestId = requestId
        self.provider = provider
        self.cwd = cwd
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.providerOptions = providerOptions
    }
}

public struct HubExecutionAgentValidateResponsePayloadIssue: Codable, Sendable, Equatable {
    public var path: [JSONValue]
    public var message: String

    public init(path: [JSONValue], message: String) {
        self.path = path
        self.message = message
    }
}

public struct HubExecutionAgentValidateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var valid: Bool
    public var issues: [HubExecutionAgentValidateResponsePayloadIssue]
    public var error: String?

    public init(requestId: String, valid: Bool, issues: [HubExecutionAgentValidateResponsePayloadIssue], error: String? = nil) {
        self.requestId = requestId
        self.valid = valid
        self.issues = issues
        self.error = error
    }
}

public struct HubExecutionAgentValidateResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.agent.validate.response"
    public var payload: HubExecutionAgentValidateResponsePayload

    public init(payload: HubExecutionAgentValidateResponsePayload) {
        self.payload = payload
    }
}

public struct HubExecutionControlRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.control.request"
    public var requestId: String
    public var executionId: String
    public var action: String

    public init(requestId: String, executionId: String, action: String) {
        self.requestId = requestId
        self.executionId = executionId
        self.action = action
    }
}

public struct HubExecutionControlResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var executionId: String
    public var action: String
    public var success: Bool
    public var error: String?

    public init(requestId: String, executionId: String, action: String, success: Bool, error: String? = nil) {
        self.requestId = requestId
        self.executionId = executionId
        self.action = action
        self.success = success
        self.error = error
    }
}

public struct HubExecutionControlResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.execution.control.response"
    public var payload: HubExecutionControlResponsePayload

    public init(payload: HubExecutionControlResponsePayload) {
        self.payload = payload
    }
}

public enum HubExecutionOutboundMessage: Codable, Sendable, Equatable {
    case hubExecutionAgentCreateResponse(HubExecutionAgentCreateResponse)
    case hubExecutionAgentValidateResponse(HubExecutionAgentValidateResponse)
    case hubExecutionControlResponse(HubExecutionControlResponse)
    case hubExecutionAgentUpdate(HubExecutionAgentUpdate)
    case hubExecutionAgentStream(HubExecutionAgentStream)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "hub.execution.agent.create.response":
            if let v = try? HubExecutionAgentCreateResponse(from: decoder) { self = .hubExecutionAgentCreateResponse(v) } else { self = .unrecognized(raw) }
        case "hub.execution.agent.validate.response":
            if let v = try? HubExecutionAgentValidateResponse(from: decoder) { self = .hubExecutionAgentValidateResponse(v) } else { self = .unrecognized(raw) }
        case "hub.execution.control.response":
            if let v = try? HubExecutionControlResponse(from: decoder) { self = .hubExecutionControlResponse(v) } else { self = .unrecognized(raw) }
        case "hub.execution.agent.update":
            if let v = try? HubExecutionAgentUpdate(from: decoder) { self = .hubExecutionAgentUpdate(v) } else { self = .unrecognized(raw) }
        case "hub.execution.agent.stream":
            if let v = try? HubExecutionAgentStream(from: decoder) { self = .hubExecutionAgentStream(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .hubExecutionAgentCreateResponse(let v): try v.encode(to: encoder)
        case .hubExecutionAgentValidateResponse(let v): try v.encode(to: encoder)
        case .hubExecutionControlResponse(let v): try v.encode(to: encoder)
        case .hubExecutionAgentUpdate(let v): try v.encode(to: encoder)
        case .hubExecutionAgentStream(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct HubManagementDaemonConnectRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.connect.request"
    public var requestId: String
    public var hubUrl: String
    public var token: String
    public var permissions: [String]?

    public init(requestId: String, hubUrl: String, token: String, permissions: [String]? = nil) {
        self.requestId = requestId
        self.hubUrl = hubUrl
        self.token = token
        self.permissions = permissions
    }
}

public struct HubManagementDaemonConnectResponsePayloadStatus: Codable, Sendable, Equatable {
    public var state: String
    public var daemonId: String?
    public var hubOrigin: String?
    public var permissions: [String]
    public var connectedAt: String?
    public var lastError: String?

    public init(state: String, daemonId: String? = nil, hubOrigin: String? = nil, permissions: [String], connectedAt: String? = nil, lastError: String? = nil) {
        self.state = state
        self.daemonId = daemonId
        self.hubOrigin = hubOrigin
        self.permissions = permissions
        self.connectedAt = connectedAt
        self.lastError = lastError
    }
}

public struct HubManagementDaemonConnectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var status: HubManagementDaemonConnectResponsePayloadStatus

    public init(requestId: String, status: HubManagementDaemonConnectResponsePayloadStatus) {
        self.requestId = requestId
        self.status = status
    }
}

public struct HubManagementDaemonConnectResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.connect.response"
    public var payload: HubManagementDaemonConnectResponsePayload

    public init(payload: HubManagementDaemonConnectResponsePayload) {
        self.payload = payload
    }
}

public struct HubManagementDaemonDisconnectRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.disconnect.request"
    public var requestId: String
    public var force: Bool?

    public init(requestId: String, force: Bool? = nil) {
        self.requestId = requestId
        self.force = force
    }
}

public struct HubManagementDaemonDisconnectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var status: HubManagementDaemonConnectResponsePayloadStatus
    public var warning: String?

    public init(requestId: String, status: HubManagementDaemonConnectResponsePayloadStatus, warning: String? = nil) {
        self.requestId = requestId
        self.status = status
        self.warning = warning
    }
}

public struct HubManagementDaemonDisconnectResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.disconnect.response"
    public var payload: HubManagementDaemonDisconnectResponsePayload

    public init(payload: HubManagementDaemonDisconnectResponsePayload) {
        self.payload = payload
    }
}

public struct HubManagementDaemonGetStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.get_status.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct HubManagementDaemonGetStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.get_status.response"
    public var payload: HubManagementDaemonConnectResponsePayload

    public init(payload: HubManagementDaemonConnectResponsePayload) {
        self.payload = payload
    }
}

public struct HubManagementDaemonPermissionsUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.permissions.update.request"
    public var requestId: String
    public var grant: [String]?
    public var revoke: [String]?

    public init(requestId: String, grant: [String]? = nil, revoke: [String]? = nil) {
        self.requestId = requestId
        self.grant = grant
        self.revoke = revoke
    }
}

public struct HubManagementDaemonPermissionsUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "hub.management.daemon.permissions.update.response"
    public var payload: HubManagementDaemonConnectResponsePayload

    public init(payload: HubManagementDaemonConnectResponsePayload) {
        self.payload = payload
    }
}

public struct KnownStatusPayloadShutdownRequested: Codable, Sendable, Equatable {
    public var status: String = "shutdown_requested"
    public var clientId: String
    public var requestId: String

    public init(clientId: String, requestId: String) {
        self.clientId = clientId
        self.requestId = requestId
    }
}

public struct KnownStatusPayloadRestartRequested: Codable, Sendable, Equatable {
    public var status: String = "restart_requested"
    public var clientId: String
    public var reason: String?
    public var requestId: String

    public init(clientId: String, reason: String? = nil, requestId: String) {
        self.clientId = clientId
        self.reason = reason
        self.requestId = requestId
    }
}

public struct KnownStatusPayloadPluginCatalogChanged: Codable, Sendable, Equatable {
    public var status: String = "plugin_catalog_changed"
    public var pluginId: String

    public init(pluginId: String) {
        self.pluginId = pluginId
    }
}

public struct KnownStatusPayloadPluginSettingsChanged: Codable, Sendable, Equatable {
    public var status: String = "plugin_settings_changed"
    public var pluginId: String
    public var settingsId: String

    public init(pluginId: String, settingsId: String) {
        self.pluginId = pluginId
        self.settingsId = settingsId
    }
}

public enum KnownStatusPayload: Codable, Sendable, Equatable {
    case agentCreated(AgentCreatedStatusPayload)
    case agentCreateFailed(AgentCreateFailedStatusPayload)
    case agentResumed(AgentResumedStatusPayload)
    case agentRefreshed(AgentRefreshedStatusPayload)
    case shutdownRequested(KnownStatusPayloadShutdownRequested)
    case restartRequested(KnownStatusPayloadRestartRequested)
    case daemonConfigChanged(DaemonConfigChangedStatusPayload)
    case pluginCatalogChanged(KnownStatusPayloadPluginCatalogChanged)
    case pluginSettingsChanged(KnownStatusPayloadPluginSettingsChanged)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "agent_created":
            if let v = try? AgentCreatedStatusPayload(from: decoder) { self = .agentCreated(v) } else { self = .unrecognized(raw) }
        case "agent_create_failed":
            if let v = try? AgentCreateFailedStatusPayload(from: decoder) { self = .agentCreateFailed(v) } else { self = .unrecognized(raw) }
        case "agent_resumed":
            if let v = try? AgentResumedStatusPayload(from: decoder) { self = .agentResumed(v) } else { self = .unrecognized(raw) }
        case "agent_refreshed":
            if let v = try? AgentRefreshedStatusPayload(from: decoder) { self = .agentRefreshed(v) } else { self = .unrecognized(raw) }
        case "shutdown_requested":
            if let v = try? KnownStatusPayloadShutdownRequested(from: decoder) { self = .shutdownRequested(v) } else { self = .unrecognized(raw) }
        case "restart_requested":
            if let v = try? KnownStatusPayloadRestartRequested(from: decoder) { self = .restartRequested(v) } else { self = .unrecognized(raw) }
        case "daemon_config_changed":
            if let v = try? DaemonConfigChangedStatusPayload(from: decoder) { self = .daemonConfigChanged(v) } else { self = .unrecognized(raw) }
        case "plugin_catalog_changed":
            if let v = try? KnownStatusPayloadPluginCatalogChanged(from: decoder) { self = .pluginCatalogChanged(v) } else { self = .unrecognized(raw) }
        case "plugin_settings_changed":
            if let v = try? KnownStatusPayloadPluginSettingsChanged(from: decoder) { self = .pluginSettingsChanged(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .agentCreated(let v): try v.encode(to: encoder)
        case .agentCreateFailed(let v): try v.encode(to: encoder)
        case .agentResumed(let v): try v.encode(to: encoder)
        case .agentRefreshed(let v): try v.encode(to: encoder)
        case .shutdownRequested(let v): try v.encode(to: encoder)
        case .restartRequested(let v): try v.encode(to: encoder)
        case .daemonConfigChanged(let v): try v.encode(to: encoder)
        case .pluginCatalogChanged(let v): try v.encode(to: encoder)
        case .pluginSettingsChanged(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct LegacyListAvailableEditorsRequest: Codable, Sendable, Equatable {
    public var type: String = "list_available_editors_request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct LegacyListAvailableEditorsResponseMessagePayloadEditor: Codable, Sendable, Equatable {
    public var id: String
    public var label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct LegacyListAvailableEditorsResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var editors: [LegacyListAvailableEditorsResponseMessagePayloadEditor]
    public var error: String?

    public init(requestId: String, editors: [LegacyListAvailableEditorsResponseMessagePayloadEditor], error: String? = nil) {
        self.requestId = requestId
        self.editors = editors
        self.error = error
    }
}

public struct LegacyListAvailableEditorsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "list_available_editors_response"
    public var payload: LegacyListAvailableEditorsResponseMessagePayload

    public init(payload: LegacyListAvailableEditorsResponseMessagePayload) {
        self.payload = payload
    }
}

public struct LegacyOpenInEditorRequest: Codable, Sendable, Equatable {
    public var type: String = "open_in_editor_request"
    public var path: String
    public var editorId: String
    public var mode: String?
    public var cwd: String?
    public var requestId: String

    public init(path: String, editorId: String, mode: String? = nil, cwd: String? = nil, requestId: String) {
        self.path = path
        self.editorId = editorId
        self.mode = mode
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct LegacyOpenInEditorResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var error: String?

    public init(requestId: String, error: String? = nil) {
        self.requestId = requestId
        self.error = error
    }
}

public struct LegacyOpenInEditorResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "open_in_editor_response"
    public var payload: LegacyOpenInEditorResponseMessagePayload

    public init(payload: LegacyOpenInEditorResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ListAvailableProvidersRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "list_available_providers_request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct ListAvailableProvidersResponsePayload: Codable, Sendable, Equatable {
    public var providers: [DaemonGetStatusResponsePayloadProvider]
    public var error: String?
    public var fetchedAt: String
    public var requestId: String

    public init(providers: [DaemonGetStatusResponsePayloadProvider], error: String? = nil, fetchedAt: String, requestId: String) {
        self.providers = providers
        self.error = error
        self.fetchedAt = fetchedAt
        self.requestId = requestId
    }
}

public struct ListAvailableProvidersResponse: Codable, Sendable, Equatable {
    public var type: String = "list_available_providers_response"
    public var payload: ListAvailableProvidersResponsePayload

    public init(payload: ListAvailableProvidersResponsePayload) {
        self.payload = payload
    }
}

public struct ListProviderFeaturesRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_features_request"
    public var draftConfig: ListCommandsRequestDraftConfig
    public var requestId: String

    public init(draftConfig: ListCommandsRequestDraftConfig, requestId: String) {
        self.draftConfig = draftConfig
        self.requestId = requestId
    }
}

public struct ListProviderFeaturesResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var features: [AgentSnapshotFeature]?
    public var error: String?
    public var fetchedAt: String
    public var requestId: String

    public init(provider: String, features: [AgentSnapshotFeature]? = nil, error: String? = nil, fetchedAt: String, requestId: String) {
        self.provider = provider
        self.features = features
        self.error = error
        self.fetchedAt = fetchedAt
        self.requestId = requestId
    }
}

public struct ListProviderFeaturesResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "list_provider_features_response"
    public var payload: ListProviderFeaturesResponseMessagePayload

    public init(payload: ListProviderFeaturesResponseMessagePayload) {
        self.payload = payload
    }
}

public struct McpServerAccessChangedPayloadCredential: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var authKind: String?
    public var redirectHost: String?
    public var permissions: [String]
    public var createdAt: String
    public var lastUsedAt: String?
    public var expiresAt: String?

    public init(id: String, label: String, authKind: String? = nil, redirectHost: String? = nil, permissions: [String], createdAt: String, lastUsedAt: String? = nil, expiresAt: String? = nil) {
        self.id = id
        self.label = label
        self.authKind = authKind
        self.redirectHost = redirectHost
        self.permissions = permissions
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
        self.expiresAt = expiresAt
    }
}

public struct McpServerAccessChangedPayloadApproval: Codable, Sendable, Equatable {
    public var id: String
    public var clientName: String
    public var redirectHost: String
    public var verificationCode: String
    public var createdAt: String
    public var expiresAt: String

    public init(id: String, clientName: String, redirectHost: String, verificationCode: String, createdAt: String, expiresAt: String) {
        self.id = id
        self.clientName = clientName
        self.redirectHost = redirectHost
        self.verificationCode = verificationCode
        self.createdAt = createdAt
        self.expiresAt = expiresAt
    }
}

public struct McpServerAccessChangedPayload: Codable, Sendable, Equatable {
    public var credentials: [McpServerAccessChangedPayloadCredential]
    public var approvals: [McpServerAccessChangedPayloadApproval]?
    public var subscriptionId: String

    public init(credentials: [McpServerAccessChangedPayloadCredential], approvals: [McpServerAccessChangedPayloadApproval]? = nil, subscriptionId: String) {
        self.credentials = credentials
        self.approvals = approvals
        self.subscriptionId = subscriptionId
    }
}

public struct McpServerAccessChanged: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.access.changed"
    public var payload: McpServerAccessChangedPayload

    public init(payload: McpServerAccessChangedPayload) {
        self.payload = payload
    }
}

public struct McpServerAccessListRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.access.list.request"
    public var requestId: String
    public var observe: Bool?

    public init(requestId: String, observe: Bool? = nil) {
        self.requestId = requestId
        self.observe = observe
    }
}

public struct McpServerAccessListResponsePayload: Codable, Sendable, Equatable {
    public var credentials: [McpServerAccessChangedPayloadCredential]
    public var approvals: [McpServerAccessChangedPayloadApproval]?
    public var requestId: String
    public var subscriptionId: String?

    public init(credentials: [McpServerAccessChangedPayloadCredential], approvals: [McpServerAccessChangedPayloadApproval]? = nil, requestId: String, subscriptionId: String? = nil) {
        self.credentials = credentials
        self.approvals = approvals
        self.requestId = requestId
        self.subscriptionId = subscriptionId
    }
}

public struct McpServerAccessListResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.access.list.response"
    public var payload: McpServerAccessListResponsePayload

    public init(payload: McpServerAccessListResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerApprovalCodesCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.approval_codes.create.request"
    public var requestId: String
    public var permissions: [String]

    public init(requestId: String, permissions: [String]) {
        self.requestId = requestId
        self.permissions = permissions
    }
}

public struct McpServerApprovalCodesCreateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var code: String
    public var expiresAt: String

    public init(requestId: String, code: String, expiresAt: String) {
        self.requestId = requestId
        self.code = code
        self.expiresAt = expiresAt
    }
}

public struct McpServerApprovalCodesCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.approval_codes.create.response"
    public var payload: McpServerApprovalCodesCreateResponsePayload

    public init(payload: McpServerApprovalCodesCreateResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerApprovalsDecideRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.approvals.decide.request"
    public var requestId: String
    public var approvalId: String
    public var decision: String
    public var permissions: [String]?

    public init(requestId: String, approvalId: String, decision: String, permissions: [String]? = nil) {
        self.requestId = requestId
        self.approvalId = approvalId
        self.decision = decision
        self.permissions = permissions
    }
}

public struct McpServerApprovalsDecideResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var approvalId: String

    public init(requestId: String, approvalId: String) {
        self.requestId = requestId
        self.approvalId = approvalId
    }
}

public struct McpServerApprovalsDecideResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.approvals.decide.response"
    public var payload: McpServerApprovalsDecideResponsePayload

    public init(payload: McpServerApprovalsDecideResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerAuthSettings: Codable, Sendable, Equatable {
    public var bearerTokens: Bool
    public var oauth: Bool?
    public var defaultPermissions: [String]

    public init(bearerTokens: Bool, oauth: Bool? = nil, defaultPermissions: [String]) {
        self.bearerTokens = bearerTokens
        self.oauth = oauth
        self.defaultPermissions = defaultPermissions
    }
}

public struct McpServerConfigureAuthPatch: Codable, Sendable, Equatable {
    public var bearerTokens: Bool?
    public var oauth: Bool?
    public var defaultPermissions: [String]?

    public init(bearerTokens: Bool? = nil, oauth: Bool? = nil, defaultPermissions: [String]? = nil) {
        self.bearerTokens = bearerTokens
        self.oauth = oauth
        self.defaultPermissions = defaultPermissions
    }
}

public struct McpServerConfigureRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.configure.request"
    public var requestId: String
    public var enabled: Bool?
    public var tunnelProviderId: String?
    public var publicUrl: String?
    public var auth: McpServerConfigureAuthPatch?

    public init(requestId: String, enabled: Bool? = nil, tunnelProviderId: String? = nil, publicUrl: String? = nil, auth: McpServerConfigureAuthPatch? = nil) {
        self.requestId = requestId
        self.enabled = enabled
        self.tunnelProviderId = tunnelProviderId
        self.publicUrl = publicUrl
        self.auth = auth
    }
}

public struct McpServerConfigureResponsePayloadStatusTunnel: Codable, Sendable, Equatable {
    public var providerId: String
    public var state: String
    public var url: String?
    public var stability: String?
    public var detail: String?
    public var error: String?

    public init(providerId: String, state: String, url: String? = nil, stability: String? = nil, detail: String? = nil, error: String? = nil) {
        self.providerId = providerId
        self.state = state
        self.url = url
        self.stability = stability
        self.detail = detail
        self.error = error
    }
}

public struct McpServerConfigureResponsePayloadStatus: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var tunnel: McpServerConfigureResponsePayloadStatusTunnel?
    public var publicUrl: String?
    public var mcpUrls: [String]
    public var auth: McpServerAuthSettings

    public init(enabled: Bool, tunnel: McpServerConfigureResponsePayloadStatusTunnel? = nil, publicUrl: String? = nil, mcpUrls: [String], auth: McpServerAuthSettings) {
        self.enabled = enabled
        self.tunnel = tunnel
        self.publicUrl = publicUrl
        self.mcpUrls = mcpUrls
        self.auth = auth
    }
}

public struct McpServerConfigureResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var status: McpServerConfigureResponsePayloadStatus

    public init(requestId: String, status: McpServerConfigureResponsePayloadStatus) {
        self.requestId = requestId
        self.status = status
    }
}

public struct McpServerConfigureResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.configure.response"
    public var payload: McpServerConfigureResponsePayload

    public init(payload: McpServerConfigureResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerCredentialsRevokeRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.credentials.revoke.request"
    public var requestId: String
    public var credentialId: String

    public init(requestId: String, credentialId: String) {
        self.requestId = requestId
        self.credentialId = credentialId
    }
}

public struct McpServerCredentialsRevokeResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var credentialId: String
    public var revoked: Bool

    public init(requestId: String, credentialId: String, revoked: Bool) {
        self.requestId = requestId
        self.credentialId = credentialId
        self.revoked = revoked
    }
}

public struct McpServerCredentialsRevokeResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.credentials.revoke.response"
    public var payload: McpServerCredentialsRevokeResponsePayload

    public init(payload: McpServerCredentialsRevokeResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerGetStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.get_status.request"
    public var requestId: String
    public var observe: Bool?

    public init(requestId: String, observe: Bool? = nil) {
        self.requestId = requestId
        self.observe = observe
    }
}

public struct McpServerGetStatusResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var status: McpServerConfigureResponsePayloadStatus
    public var subscriptionId: String?

    public init(requestId: String, status: McpServerConfigureResponsePayloadStatus, subscriptionId: String? = nil) {
        self.requestId = requestId
        self.status = status
        self.subscriptionId = subscriptionId
    }
}

public struct McpServerGetStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.get_status.response"
    public var payload: McpServerGetStatusResponsePayload

    public init(payload: McpServerGetStatusResponsePayload) {
        self.payload = payload
    }
}

public struct McpServerStatusChangedPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var status: McpServerConfigureResponsePayloadStatus

    public init(subscriptionId: String, status: McpServerConfigureResponsePayloadStatus) {
        self.subscriptionId = subscriptionId
        self.status = status
    }
}

public struct McpServerStatusChanged: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.status.changed"
    public var payload: McpServerStatusChangedPayload

    public init(payload: McpServerStatusChangedPayload) {
        self.payload = payload
    }
}

public struct McpServerTokensCreateRequest: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.tokens.create.request"
    public var requestId: String
    public var label: String
    public var permissions: [String]
    public var expiresAt: String?

    public init(requestId: String, label: String, permissions: [String], expiresAt: String? = nil) {
        self.requestId = requestId
        self.label = label
        self.permissions = permissions
        self.expiresAt = expiresAt
    }
}

public struct McpServerTokensCreateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var credential: McpServerAccessChangedPayloadCredential
    public var token: String

    public init(requestId: String, credential: McpServerAccessChangedPayloadCredential, token: String) {
        self.requestId = requestId
        self.credential = credential
        self.token = token
    }
}

public struct McpServerTokensCreateResponse: Codable, Sendable, Equatable {
    public var type: String = "mcp_server.tokens.create.response"
    public var payload: McpServerTokensCreateResponsePayload

    public init(payload: McpServerTokensCreateResponsePayload) {
        self.payload = payload
    }
}

public struct MutableDaemonConfigPatchRelay: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var requireProtectedSecurity: Bool?

    public init(enabled: Bool? = nil, requireProtectedSecurity: Bool? = nil) {
        self.enabled = enabled
        self.requireProtectedSecurity = requireProtectedSecurity
    }
}

public struct MutableDaemonConfigPatchMcp: Codable, Sendable, Equatable {
    public var injectIntoAgents: Bool?

    public init(injectIntoAgents: Bool? = nil) {
        self.injectIntoAgents = injectIntoAgents
    }
}

public struct MutableDaemonConfigPatchTools: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var groups: DaemonConfigChangedStatusPayloadConfigToolsGroups?

    public init(enabled: Bool? = nil, groups: DaemonConfigChangedStatusPayloadConfigToolsGroups? = nil) {
        self.enabled = enabled
        self.groups = groups
    }
}

public struct MutableDaemonConfigPatchBrowserTools: Codable, Sendable, Equatable {
    public var enabled: Bool?

    public init(enabled: Bool? = nil) {
        self.enabled = enabled
    }
}

public struct MutableDaemonConfigPatchMetadataGeneration: Codable, Sendable, Equatable {
    public var providers: [DaemonConfigChangedStatusPayloadConfigMetadataGenerationProvider]?
    public var instructions: String?

    public init(providers: [DaemonConfigChangedStatusPayloadConfigMetadataGenerationProvider]? = nil, instructions: String? = nil) {
        self.providers = providers
        self.instructions = instructions
    }
}

public struct MutableDaemonConfigPatchFeaturesDictation: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var stt: JSONValue?

    public init(enabled: Bool? = nil, stt: JSONValue? = nil) {
        self.enabled = enabled
        self.stt = stt
    }
}

public struct MutableDaemonConfigPatchFeaturesVoiceModeLlm: Codable, Sendable, Equatable {
    public var provider: String?
    public var model: String?

    public init(provider: String? = nil, model: String? = nil) {
        self.provider = provider
        self.model = model
    }
}

public struct MutableDaemonConfigPatchFeaturesVoiceModeTurnDetection: Codable, Sendable, Equatable {
    public var provider: String?

    public init(provider: String? = nil) {
        self.provider = provider
    }
}

public struct MutableDaemonConfigPatchFeaturesVoiceMode: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var stt: JSONValue?
    public var tts: JSONValue?
    public var llm: MutableDaemonConfigPatchFeaturesVoiceModeLlm?
    public var turnDetection: MutableDaemonConfigPatchFeaturesVoiceModeTurnDetection?

    public init(enabled: Bool? = nil, stt: JSONValue? = nil, tts: JSONValue? = nil, llm: MutableDaemonConfigPatchFeaturesVoiceModeLlm? = nil, turnDetection: MutableDaemonConfigPatchFeaturesVoiceModeTurnDetection? = nil) {
        self.enabled = enabled
        self.stt = stt
        self.tts = tts
        self.llm = llm
        self.turnDetection = turnDetection
    }
}

public struct MutableDaemonConfigPatchFeatures: Codable, Sendable, Equatable {
    public var dictation: MutableDaemonConfigPatchFeaturesDictation?
    public var voiceMode: MutableDaemonConfigPatchFeaturesVoiceMode?

    public init(dictation: MutableDaemonConfigPatchFeaturesDictation? = nil, voiceMode: MutableDaemonConfigPatchFeaturesVoiceMode? = nil) {
        self.dictation = dictation
        self.voiceMode = voiceMode
    }
}

public struct MutableDaemonConfigPatch: Codable, Sendable, Equatable {
    public var relay: MutableDaemonConfigPatchRelay?
    public var mcp: MutableDaemonConfigPatchMcp?
    public var tools: MutableDaemonConfigPatchTools?
    public var usage: DaemonConfigChangedStatusPayloadConfigUsage?
    public var browserTools: MutableDaemonConfigPatchBrowserTools?
    public var providers: [String: DaemonConfigChangedStatusPayloadConfigProvidersValue]?
    public var removeProviders: [String]?
    public var metadataGeneration: MutableDaemonConfigPatchMetadataGeneration?
    public var autoArchiveAfterMerge: Bool?
    public var enableTerminalAgentHooks: Bool?
    public var idleRuntimeCleanup: Bool?
    public var resumeOnStartup: Bool?
    public var resumePrompt: String?
    public var appendSystemPrompt: String?
    public var terminalProfiles: [DaemonConfigChangedStatusPayloadConfigTerminalProfile]?
    public var agentProfiles: [AgentProfile]?
    public var pluginsEnabled: Bool?
    public var plugins: [String: DaemonConfigChangedStatusPayloadConfigPluginsValue]?
    public var features: MutableDaemonConfigPatchFeatures?

    public init(relay: MutableDaemonConfigPatchRelay? = nil, mcp: MutableDaemonConfigPatchMcp? = nil, tools: MutableDaemonConfigPatchTools? = nil, usage: DaemonConfigChangedStatusPayloadConfigUsage? = nil, browserTools: MutableDaemonConfigPatchBrowserTools? = nil, providers: [String: DaemonConfigChangedStatusPayloadConfigProvidersValue]? = nil, removeProviders: [String]? = nil, metadataGeneration: MutableDaemonConfigPatchMetadataGeneration? = nil, autoArchiveAfterMerge: Bool? = nil, enableTerminalAgentHooks: Bool? = nil, idleRuntimeCleanup: Bool? = nil, resumeOnStartup: Bool? = nil, resumePrompt: String? = nil, appendSystemPrompt: String? = nil, terminalProfiles: [DaemonConfigChangedStatusPayloadConfigTerminalProfile]? = nil, agentProfiles: [AgentProfile]? = nil, pluginsEnabled: Bool? = nil, plugins: [String: DaemonConfigChangedStatusPayloadConfigPluginsValue]? = nil, features: MutableDaemonConfigPatchFeatures? = nil) {
        self.relay = relay
        self.mcp = mcp
        self.tools = tools
        self.usage = usage
        self.browserTools = browserTools
        self.providers = providers
        self.removeProviders = removeProviders
        self.metadataGeneration = metadataGeneration
        self.autoArchiveAfterMerge = autoArchiveAfterMerge
        self.enableTerminalAgentHooks = enableTerminalAgentHooks
        self.idleRuntimeCleanup = idleRuntimeCleanup
        self.resumeOnStartup = resumeOnStartup
        self.resumePrompt = resumePrompt
        self.appendSystemPrompt = appendSystemPrompt
        self.terminalProfiles = terminalProfiles
        self.agentProfiles = agentProfiles
        self.pluginsEnabled = pluginsEnabled
        self.plugins = plugins
        self.features = features
    }
}

public struct NetworkTunnelCreateTicketRequest: Codable, Sendable, Equatable {
    public var type: String = "network.tunnel.create_ticket.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct NetworkTunnelCreateTicketResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var ticket: String
    public var expiresAtMs: Int

    public init(requestId: String, ticket: String, expiresAtMs: Int) {
        self.requestId = requestId
        self.ticket = ticket
        self.expiresAtMs = expiresAtMs
    }
}

public struct NetworkTunnelCreateTicketResponse: Codable, Sendable, Equatable {
    public var type: String = "network.tunnel.create_ticket.response"
    public var payload: NetworkTunnelCreateTicketResponsePayload

    public init(payload: NetworkTunnelCreateTicketResponsePayload) {
        self.payload = payload
    }
}

public struct NotificationEventsPreferences: Codable, Sendable, Equatable {
    public var agentPermission: Bool?
    public var agentError: Bool?
    public var agentFinished: Bool?
    public var terminalNeedsInput: Bool?
    public var terminalFinished: Bool?

    public init(agentPermission: Bool? = nil, agentError: Bool? = nil, agentFinished: Bool? = nil, terminalNeedsInput: Bool? = nil, terminalFinished: Bool? = nil) {
        self.agentPermission = agentPermission
        self.agentError = agentError
        self.agentFinished = agentFinished
        self.terminalNeedsInput = terminalNeedsInput
        self.terminalFinished = terminalFinished
    }
}

public struct NotificationPluginsPreferences: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var muted: [String]?

    public init(enabled: Bool? = nil, muted: [String]? = nil) {
        self.enabled = enabled
        self.muted = muted
    }
}

public struct NotificationPreferences: Codable, Sendable, Equatable {
    public var enabled: Bool?
    public var events: NotificationEventsPreferences?
    public var plugins: NotificationPluginsPreferences?

    public init(enabled: Bool? = nil, events: NotificationEventsPreferences? = nil, plugins: NotificationPluginsPreferences? = nil) {
        self.enabled = enabled
        self.events = events
        self.plugins = plugins
    }
}

public struct OpenProjectRequest: Codable, Sendable, Equatable {
    public var type: String = "open_project_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct OpenProjectResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace?
    public var error: String?
    public var errorCode: String?

    public init(requestId: String, workspace: WorkspaceCreateResponsePayloadCreationWorkspace? = nil, error: String? = nil, errorCode: String? = nil) {
        self.requestId = requestId
        self.workspace = workspace
        self.error = error
        self.errorCode = errorCode
    }
}

public struct OpenProjectResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "open_project_response"
    public var payload: OpenProjectResponseMessagePayload

    public init(payload: OpenProjectResponseMessagePayload) {
        self.payload = payload
    }
}

public struct PaseoConfigRawWorktreeServicePorts: Codable, Sendable, Equatable {
    public var range: String?
    public var portScript: String?

    public init(range: String? = nil, portScript: String? = nil) {
        self.range = range
        self.portScript = portScript
    }
}

public struct PaseoConfigRawWorktree: Codable, Sendable, Equatable {
    public var setup: JSONValue?
    public var teardown: JSONValue?
    public var teardownTimeoutMs: JSONValue?
    public var terminals: JSONValue?
    public var servicePorts: PaseoConfigRawWorktreeServicePorts?

    public init(setup: JSONValue? = nil, teardown: JSONValue? = nil, teardownTimeoutMs: JSONValue? = nil, terminals: JSONValue? = nil, servicePorts: PaseoConfigRawWorktreeServicePorts? = nil) {
        self.setup = setup
        self.teardown = teardown
        self.teardownTimeoutMs = teardownTimeoutMs
        self.terminals = terminals
        self.servicePorts = servicePorts
    }
}

public struct PaseoConfigRawScriptsValue: Codable, Sendable, Equatable {
    public var type: JSONValue?
    public var command: JSONValue?
    public var port: JSONValue?

    public init(type: JSONValue? = nil, command: JSONValue? = nil, port: JSONValue? = nil) {
        self.type = type
        self.command = command
        self.port = port
    }
}

public struct PaseoConfigRawMetadataGenerationTitle: Codable, Sendable, Equatable {
    public var instructions: String?

    public init(instructions: String? = nil) {
        self.instructions = instructions
    }
}

public struct PaseoConfigRawMetadataGeneration: Codable, Sendable, Equatable {
    public var title: PaseoConfigRawMetadataGenerationTitle?
    public var branchName: PaseoConfigRawMetadataGenerationTitle?
    public var commitMessage: PaseoConfigRawMetadataGenerationTitle?
    public var pullRequest: PaseoConfigRawMetadataGenerationTitle?

    public init(title: PaseoConfigRawMetadataGenerationTitle? = nil, branchName: PaseoConfigRawMetadataGenerationTitle? = nil, commitMessage: PaseoConfigRawMetadataGenerationTitle? = nil, pullRequest: PaseoConfigRawMetadataGenerationTitle? = nil) {
        self.title = title
        self.branchName = branchName
        self.commitMessage = commitMessage
        self.pullRequest = pullRequest
    }
}

public struct PaseoConfigRaw: Codable, Sendable, Equatable {
    public var worktree: PaseoConfigRawWorktree?
    public var scripts: [String: PaseoConfigRawScriptsValue]?
    public var metadataGeneration: PaseoConfigRawMetadataGeneration?

    public init(worktree: PaseoConfigRawWorktree? = nil, scripts: [String: PaseoConfigRawScriptsValue]? = nil, metadataGeneration: PaseoConfigRawMetadataGeneration? = nil) {
        self.worktree = worktree
        self.scripts = scripts
        self.metadataGeneration = metadataGeneration
    }
}

public struct PaseoWorktreeListRequest: Codable, Sendable, Equatable {
    public var type: String = "paseo_worktree_list_request"
    public var cwd: String?
    public var repoRoot: String?
    public var requestId: String

    public init(cwd: String? = nil, repoRoot: String? = nil, requestId: String) {
        self.cwd = cwd
        self.repoRoot = repoRoot
        self.requestId = requestId
    }
}

public struct PaseoWorktreeListResponsePayloadWorktree: Codable, Sendable, Equatable {
    public var worktreePath: String
    public var createdAt: String
    public var branchName: String?
    public var head: String?

    public init(worktreePath: String, createdAt: String, branchName: String? = nil, head: String? = nil) {
        self.worktreePath = worktreePath
        self.createdAt = createdAt
        self.branchName = branchName
        self.head = head
    }
}

public struct PaseoWorktreeListResponsePayload: Codable, Sendable, Equatable {
    public var worktrees: [PaseoWorktreeListResponsePayloadWorktree]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(worktrees: [PaseoWorktreeListResponsePayloadWorktree], error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.worktrees = worktrees
        self.error = error
        self.requestId = requestId
    }
}

public struct PaseoWorktreeListResponse: Codable, Sendable, Equatable {
    public var type: String = "paseo_worktree_list_response"
    public var payload: PaseoWorktreeListResponsePayload

    public init(payload: PaseoWorktreeListResponsePayload) {
        self.payload = payload
    }
}

public struct PingMessage: Codable, Sendable, Equatable {
    public var type: String = "ping"
    public var requestId: String
    public var clientSentAt: Int?

    public init(requestId: String, clientSentAt: Int? = nil) {
        self.requestId = requestId
        self.clientSentAt = clientSentAt
    }
}

public struct PluginCatalogGetRequestCachedClientBundle: Codable, Sendable, Equatable {
    public var id: String
    public var clientBundleHash: String

    public init(id: String, clientBundleHash: String) {
        self.id = id
        self.clientBundleHash = clientBundleHash
    }
}

public struct PluginCatalogGetRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.catalog.get.request"
    public var requestId: String
    public var cachedClientBundles: [PluginCatalogGetRequestCachedClientBundle]?

    public init(requestId: String, cachedClientBundles: [PluginCatalogGetRequestCachedClientBundle]? = nil) {
        self.requestId = requestId
        self.cachedClientBundles = cachedClientBundles
    }
}

public struct PluginCatalogGetResponsePayloadPluginRequirements: Codable, Sendable, Equatable {
    public var paseo: String?
    public var app: String?

    public init(paseo: String? = nil, app: String? = nil) {
        self.paseo = paseo
        self.app = app
    }
}

public struct PluginCatalogGetResponsePayloadPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var clientBundle: String?
    public var clientBundleHash: String?
    public var requirements: PluginCatalogGetResponsePayloadPluginRequirements?

    public init(id: String, clientBundle: String? = nil, clientBundleHash: String? = nil, requirements: PluginCatalogGetResponsePayloadPluginRequirements? = nil) {
        self.id = id
        self.clientBundle = clientBundle
        self.clientBundleHash = clientBundleHash
        self.requirements = requirements
    }
}

public struct PluginCatalogGetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginCatalogGetResponsePayloadPlugin]

    public init(requestId: String, plugins: [PluginCatalogGetResponsePayloadPlugin]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginCatalogGetResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.catalog.get.response"
    public var payload: PluginCatalogGetResponsePayload

    public init(payload: PluginCatalogGetResponsePayload) {
        self.payload = payload
    }
}

public struct PluginDirectoryInspectRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.directory.inspect.request"
    public var requestId: String
    public var path: String

    public init(requestId: String, path: String) {
        self.requestId = requestId
        self.path = path
    }
}

public struct PluginDirectoryInspectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var id: String

    public init(requestId: String, id: String) {
        self.requestId = requestId
        self.id = id
    }
}

public struct PluginDirectoryInspectResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.directory.inspect.response"
    public var payload: PluginDirectoryInspectResponsePayload

    public init(payload: PluginDirectoryInspectResponsePayload) {
        self.payload = payload
    }
}

public struct PluginDirectoryInstallRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.directory.install.request"
    public var requestId: String
    public var path: String
    public var id: String?

    public init(requestId: String, path: String, id: String? = nil) {
        self.requestId = requestId
        self.path = path
        self.id = id
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginNpm: Codable, Sendable, Equatable {
    public var packageName: String
    public var requestedSpec: String
    public var version: String
    public var integrity: String

    public init(packageName: String, requestedSpec: String, version: String, integrity: String) {
        self.packageName = packageName
        self.requestedSpec = requestedSpec
        self.version = version
        self.integrity = integrity
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginInstallationIdentityDirectory: Codable, Sendable, Equatable {
    public var kind: String = "directory"
    public var path: String

    public init(path: String) {
        self.path = path
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGitRegistry: Codable, Sendable, Equatable {
    public var url: String
    public var id: String

    public init(url: String, id: String) {
        self.url = url
        self.id = id
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGit: Codable, Sendable, Equatable {
    public var kind: String = "git"
    public var remote: String
    public var pluginPath: String
    public var registry: PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGitRegistry?

    public init(remote: String, pluginPath: String, registry: PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGitRegistry? = nil) {
        self.remote = remote
        self.pluginPath = pluginPath
        self.registry = registry
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginInstallationIdentityNpm: Codable, Sendable, Equatable {
    public var kind: String = "npm"
    public var packageName: String
    public var pluginPath: String
    public var registry: PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGitRegistry?

    public init(packageName: String, pluginPath: String, registry: PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGitRegistry? = nil) {
        self.packageName = packageName
        self.pluginPath = pluginPath
        self.registry = registry
    }
}

public enum PluginDirectoryInstallResponsePayloadPluginInstallationIdentity: Codable, Sendable, Equatable {
    case directory(PluginDirectoryInstallResponsePayloadPluginInstallationIdentityDirectory)
    case git(PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGit)
    case npm(PluginDirectoryInstallResponsePayloadPluginInstallationIdentityNpm)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "directory":
            if let v = try? PluginDirectoryInstallResponsePayloadPluginInstallationIdentityDirectory(from: decoder) { self = .directory(v) } else { self = .unrecognized(raw) }
        case "git":
            if let v = try? PluginDirectoryInstallResponsePayloadPluginInstallationIdentityGit(from: decoder) { self = .git(v) } else { self = .unrecognized(raw) }
        case "npm":
            if let v = try? PluginDirectoryInstallResponsePayloadPluginInstallationIdentityNpm(from: decoder) { self = .npm(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .directory(let v): try v.encode(to: encoder)
        case .git(let v): try v.encode(to: encoder)
        case .npm(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PluginDirectoryInstallResponsePayloadPluginInstallation: Codable, Sendable, Equatable {
    public var identity: PluginDirectoryInstallResponsePayloadPluginInstallationIdentity
    public var currentRevision: String?

    public init(identity: PluginDirectoryInstallResponsePayloadPluginInstallationIdentity, currentRevision: String? = nil) {
        self.identity = identity
        self.currentRevision = currentRevision
    }
}

public struct PluginDirectoryInstallResponsePayloadPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var name: String?
    public var icon: String?
    public var media: [String]?
    public var description: String?
    public var path: String
    public var enabled: Bool
    public var required: Bool?
    public var status: String
    public var source: String?
    public var npm: PluginDirectoryInstallResponsePayloadPluginNpm?
    public var installation: PluginDirectoryInstallResponsePayloadPluginInstallation?
    public var remote: String?
    public var ref: String?
    public var commit: String?
    public var error: String?

    public init(id: String, name: String? = nil, icon: String? = nil, media: [String]? = nil, description: String? = nil, path: String, enabled: Bool, required: Bool? = nil, status: String, source: String? = nil, npm: PluginDirectoryInstallResponsePayloadPluginNpm? = nil, installation: PluginDirectoryInstallResponsePayloadPluginInstallation? = nil, remote: String? = nil, ref: String? = nil, commit: String? = nil, error: String? = nil) {
        self.id = id
        self.name = name
        self.icon = icon
        self.media = media
        self.description = description
        self.path = path
        self.enabled = enabled
        self.required = required
        self.status = status
        self.source = source
        self.npm = npm
        self.installation = installation
        self.remote = remote
        self.ref = ref
        self.commit = commit
        self.error = error
    }
}

public struct PluginDirectoryInstallResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugin: PluginDirectoryInstallResponsePayloadPlugin

    public init(requestId: String, plugin: PluginDirectoryInstallResponsePayloadPlugin) {
        self.requestId = requestId
        self.plugin = plugin
    }
}

public struct PluginDirectoryInstallResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.directory.install.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginDisableRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.disable.request"
    public var requestId: String
    public var pluginId: String

    public init(requestId: String, pluginId: String) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginDisableResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.disable.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginEnableRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.enable.request"
    public var requestId: String
    public var pluginId: String

    public init(requestId: String, pluginId: String) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginEnableResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.enable.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginListRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.list.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct PluginListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginDirectoryInstallResponsePayloadPlugin]

    public init(requestId: String, plugins: [PluginDirectoryInstallResponsePayloadPlugin]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginListResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.list.response"
    public var payload: PluginListResponsePayload

    public init(payload: PluginListResponsePayload) {
        self.payload = payload
    }
}

public struct PluginLogEntry: Codable, Sendable, Equatable {
    public var sequence: Int
    public var timestamp: String
    public var stream: String
    public var message: String

    public init(sequence: Int, timestamp: String, stream: String, message: String) {
        self.sequence = sequence
        self.timestamp = timestamp
        self.stream = stream
        self.message = message
    }
}

public struct PluginLogsGetRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.logs.get.request"
    public var requestId: String
    public var pluginId: String

    public init(requestId: String, pluginId: String) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginLogsGetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var pluginId: String
    public var entries: [PluginLogEntry]

    public init(requestId: String, pluginId: String, entries: [PluginLogEntry]) {
        self.requestId = requestId
        self.pluginId = pluginId
        self.entries = entries
    }
}

public struct PluginLogsGetResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.logs.get.response"
    public var payload: PluginLogsGetResponsePayload

    public init(payload: PluginLogsGetResponsePayload) {
        self.payload = payload
    }
}

public struct PluginNotificationMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var serverId: String?
    public var pluginId: String
    public var notificationId: String
    public var title: String
    public var body: String
    public var open: JSONValue?
    public var data: [String: JSONValue]?
    public var shouldNotify: Bool

    public init(subscriptionId: String? = nil, serverId: String? = nil, pluginId: String, notificationId: String, title: String, body: String, open: JSONValue? = nil, data: [String: JSONValue]? = nil, shouldNotify: Bool) {
        self.subscriptionId = subscriptionId
        self.serverId = serverId
        self.pluginId = pluginId
        self.notificationId = notificationId
        self.title = title
        self.body = body
        self.open = open
        self.data = data
        self.shouldNotify = shouldNotify
    }
}

public struct PluginNotificationMessage: Codable, Sendable, Equatable {
    public var type: String = "plugin.notification"
    public var payload: PluginNotificationMessagePayload

    public init(payload: PluginNotificationMessagePayload) {
        self.payload = payload
    }
}

public struct PluginRegistryGetRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.registry.get.request"
    public var requestId: String
    public var id: String

    public init(requestId: String, id: String) {
        self.requestId = requestId
        self.id = id
    }
}

public struct PluginRegistryGetResponsePayloadPluginTranslationsValue: Codable, Sendable, Equatable {
    public var name: String?
    public var description: String?
    public var media: [String]?

    public init(name: String? = nil, description: String? = nil, media: [String]? = nil) {
        self.name = name
        self.description = description
        self.media = media
    }
}

public struct PluginRegistryGetResponsePayloadPluginAuthor: Codable, Sendable, Equatable {
    public var github: String
    public var name: String?
    public var npm: String?
    public var bio: String?
    public var website: String?

    public init(github: String, name: String? = nil, npm: String? = nil, bio: String? = nil, website: String? = nil) {
        self.github = github
        self.name = name
        self.npm = npm
        self.bio = bio
        self.website = website
    }
}

public struct PluginRegistryGetResponsePayloadPluginRepository: Codable, Sendable, Equatable {
    public var url: String
    public var commit: String?

    public init(url: String, commit: String? = nil) {
        self.url = url
        self.commit = commit
    }
}

public struct PluginRegistryGetResponsePayloadPluginArtifact: Codable, Sendable, Equatable {
    public var kind: String
    public var package: String?
    public var version: String?
    public var commit: String?
    public var tag: String?

    public init(kind: String, package: String? = nil, version: String? = nil, commit: String? = nil, tag: String? = nil) {
        self.kind = kind
        self.package = package
        self.version = version
        self.commit = commit
        self.tag = tag
    }
}

public struct PluginRegistryGetResponsePayloadPluginLink: Codable, Sendable, Equatable {
    public var label: String
    public var url: String
    public var icon: String?

    public init(label: String, url: String, icon: String? = nil) {
        self.label = label
        self.url = url
        self.icon = icon
    }
}

public struct PluginRegistryGetResponsePayloadPluginFundingItem: Codable, Sendable, Equatable {
    public var url: String
    public var platform: String?
    public var label: String?

    public init(url: String, platform: String? = nil, label: String? = nil) {
        self.url = url
        self.platform = platform
        self.label = label
    }
}

public struct PluginRegistryGetResponsePayloadPluginScorecardSummaryHealth: Codable, Sendable, Equatable {
    public var grade: String

    public init(grade: String) {
        self.grade = grade
    }
}

public struct PluginRegistryGetResponsePayloadPluginScorecardSummaryReview: Codable, Sendable, Equatable {
    public var status: String
    public var score: Int
    public var noteCount: Int?

    public init(status: String, score: Int, noteCount: Int? = nil) {
        self.status = status
        self.score = score
        self.noteCount = noteCount
    }
}

public struct PluginRegistryGetResponsePayloadPluginScorecardSummary: Codable, Sendable, Equatable {
    public var health: PluginRegistryGetResponsePayloadPluginScorecardSummaryHealth?
    public var review: PluginRegistryGetResponsePayloadPluginScorecardSummaryReview?

    public init(health: PluginRegistryGetResponsePayloadPluginScorecardSummaryHealth? = nil, review: PluginRegistryGetResponsePayloadPluginScorecardSummaryReview? = nil) {
        self.health = health
        self.review = review
    }
}

public struct PluginRegistryGetResponsePayloadPluginHealthSignal: Codable, Sendable, Equatable {
    public var id: String
    public var label: String?
    public var summary: String

    public init(id: String, label: String? = nil, summary: String) {
        self.id = id
        self.label = label
        self.summary = summary
    }
}

public struct PluginRegistryGetResponsePayloadPluginHealth: Codable, Sendable, Equatable {
    public var grade: String
    public var summary: String
    public var signals: [PluginRegistryGetResponsePayloadPluginHealthSignal]

    public init(grade: String, summary: String, signals: [PluginRegistryGetResponsePayloadPluginHealthSignal]) {
        self.grade = grade
        self.summary = summary
        self.signals = signals
    }
}

public struct PluginRegistryGetResponsePayloadPluginReviewNote: Codable, Sendable, Equatable {
    public var id: String
    public var label: String?
    public var summary: String
    public var details: String?

    public init(id: String, label: String? = nil, summary: String, details: String? = nil) {
        self.id = id
        self.label = label
        self.summary = summary
        self.details = details
    }
}

public struct PluginRegistryGetResponsePayloadPluginReview: Codable, Sendable, Equatable {
    public var status: String
    public var score: Int
    public var reviewedAt: String?
    public var reviewUrl: String?
    public var policyUrl: String?
    public var platforms: [String]?
    public var notes: [PluginRegistryGetResponsePayloadPluginReviewNote]
    public var passed: [PluginRegistryGetResponsePayloadPluginReviewNote]
    public var capabilities: [PluginRegistryGetResponsePayloadPluginReviewNote]

    public init(status: String, score: Int, reviewedAt: String? = nil, reviewUrl: String? = nil, policyUrl: String? = nil, platforms: [String]? = nil, notes: [PluginRegistryGetResponsePayloadPluginReviewNote], passed: [PluginRegistryGetResponsePayloadPluginReviewNote], capabilities: [PluginRegistryGetResponsePayloadPluginReviewNote]) {
        self.status = status
        self.score = score
        self.reviewedAt = reviewedAt
        self.reviewUrl = reviewUrl
        self.policyUrl = policyUrl
        self.platforms = platforms
        self.notes = notes
        self.passed = passed
        self.capabilities = capabilities
    }
}

public struct PluginRegistryGetResponsePayloadPluginHistoryItem: Codable, Sendable, Equatable {
    public var label: String
    public var kind: String
    public var version: String?
    public var commit: String?
    public var tag: String?
    public var publishedAt: String
    public var url: String?
    public var reviewUrl: String?

    public init(label: String, kind: String, version: String? = nil, commit: String? = nil, tag: String? = nil, publishedAt: String, url: String? = nil, reviewUrl: String? = nil) {
        self.label = label
        self.kind = kind
        self.version = version
        self.commit = commit
        self.tag = tag
        self.publishedAt = publishedAt
        self.url = url
        self.reviewUrl = reviewUrl
    }
}

public struct PluginRegistryGetResponsePayloadPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var description: String
    public var translations: [String: PluginRegistryGetResponsePayloadPluginTranslationsValue]?
    public var license: String?
    public var requirements: PluginCatalogGetResponsePayloadPluginRequirements?
    public var categories: [String]
    public var author: PluginRegistryGetResponsePayloadPluginAuthor
    public var repository: PluginRegistryGetResponsePayloadPluginRepository
    public var artifact: PluginRegistryGetResponsePayloadPluginArtifact
    public var icon: String?
    public var media: [String]
    public var links: [PluginRegistryGetResponsePayloadPluginLink]?
    public var funding: [PluginRegistryGetResponsePayloadPluginFundingItem]?
    public var scorecardSummary: PluginRegistryGetResponsePayloadPluginScorecardSummary?
    public var submittedAt: String
    public var reviewedAt: String
    public var updatedAt: String
    public var publishedAt: String
    public var installs: Int?
    public var readme: String
    public var overviewTranslations: [String: String]?
    public var health: PluginRegistryGetResponsePayloadPluginHealth?
    public var review: PluginRegistryGetResponsePayloadPluginReview?
    public var history: [PluginRegistryGetResponsePayloadPluginHistoryItem]?

    public init(id: String, name: String, description: String, translations: [String: PluginRegistryGetResponsePayloadPluginTranslationsValue]? = nil, license: String? = nil, requirements: PluginCatalogGetResponsePayloadPluginRequirements? = nil, categories: [String], author: PluginRegistryGetResponsePayloadPluginAuthor, repository: PluginRegistryGetResponsePayloadPluginRepository, artifact: PluginRegistryGetResponsePayloadPluginArtifact, icon: String? = nil, media: [String], links: [PluginRegistryGetResponsePayloadPluginLink]? = nil, funding: [PluginRegistryGetResponsePayloadPluginFundingItem]? = nil, scorecardSummary: PluginRegistryGetResponsePayloadPluginScorecardSummary? = nil, submittedAt: String, reviewedAt: String, updatedAt: String, publishedAt: String, installs: Int? = nil, readme: String, overviewTranslations: [String: String]? = nil, health: PluginRegistryGetResponsePayloadPluginHealth? = nil, review: PluginRegistryGetResponsePayloadPluginReview? = nil, history: [PluginRegistryGetResponsePayloadPluginHistoryItem]? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.translations = translations
        self.license = license
        self.requirements = requirements
        self.categories = categories
        self.author = author
        self.repository = repository
        self.artifact = artifact
        self.icon = icon
        self.media = media
        self.links = links
        self.funding = funding
        self.scorecardSummary = scorecardSummary
        self.submittedAt = submittedAt
        self.reviewedAt = reviewedAt
        self.updatedAt = updatedAt
        self.publishedAt = publishedAt
        self.installs = installs
        self.readme = readme
        self.overviewTranslations = overviewTranslations
        self.health = health
        self.review = review
        self.history = history
    }
}

public struct PluginRegistryGetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugin: PluginRegistryGetResponsePayloadPlugin

    public init(requestId: String, plugin: PluginRegistryGetResponsePayloadPlugin) {
        self.requestId = requestId
        self.plugin = plugin
    }
}

public struct PluginRegistryGetResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.registry.get.response"
    public var payload: PluginRegistryGetResponsePayload

    public init(payload: PluginRegistryGetResponsePayload) {
        self.payload = payload
    }
}

public struct PluginRegistryListRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.registry.list.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct PluginRegistryListResponsePayloadIndexRegistry: Codable, Sendable, Equatable {
    public var name: String
    public var url: String
    public var reviewPolicyUrl: String?

    public init(name: String, url: String, reviewPolicyUrl: String? = nil) {
        self.name = name
        self.url = url
        self.reviewPolicyUrl = reviewPolicyUrl
    }
}

public struct PluginRegistryListResponsePayloadIndexCategory: Codable, Sendable, Equatable {
    public var slug: String
    public var label: String
    public var description: String?

    public init(slug: String, label: String, description: String? = nil) {
        self.slug = slug
        self.label = label
        self.description = description
    }
}

public struct PluginRegistryListResponsePayloadIndexPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var name: String
    public var description: String
    public var translations: [String: PluginRegistryGetResponsePayloadPluginTranslationsValue]?
    public var license: String?
    public var requirements: PluginCatalogGetResponsePayloadPluginRequirements?
    public var categories: [String]
    public var author: PluginRegistryGetResponsePayloadPluginAuthor
    public var repository: PluginRegistryGetResponsePayloadPluginRepository
    public var artifact: PluginRegistryGetResponsePayloadPluginArtifact
    public var icon: String?
    public var media: [String]
    public var links: [PluginRegistryGetResponsePayloadPluginLink]?
    public var funding: [PluginRegistryGetResponsePayloadPluginFundingItem]?
    public var scorecardSummary: PluginRegistryGetResponsePayloadPluginScorecardSummary?
    public var submittedAt: String
    public var reviewedAt: String
    public var updatedAt: String
    public var publishedAt: String
    public var installs: Int?

    public init(id: String, name: String, description: String, translations: [String: PluginRegistryGetResponsePayloadPluginTranslationsValue]? = nil, license: String? = nil, requirements: PluginCatalogGetResponsePayloadPluginRequirements? = nil, categories: [String], author: PluginRegistryGetResponsePayloadPluginAuthor, repository: PluginRegistryGetResponsePayloadPluginRepository, artifact: PluginRegistryGetResponsePayloadPluginArtifact, icon: String? = nil, media: [String], links: [PluginRegistryGetResponsePayloadPluginLink]? = nil, funding: [PluginRegistryGetResponsePayloadPluginFundingItem]? = nil, scorecardSummary: PluginRegistryGetResponsePayloadPluginScorecardSummary? = nil, submittedAt: String, reviewedAt: String, updatedAt: String, publishedAt: String, installs: Int? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.translations = translations
        self.license = license
        self.requirements = requirements
        self.categories = categories
        self.author = author
        self.repository = repository
        self.artifact = artifact
        self.icon = icon
        self.media = media
        self.links = links
        self.funding = funding
        self.scorecardSummary = scorecardSummary
        self.submittedAt = submittedAt
        self.reviewedAt = reviewedAt
        self.updatedAt = updatedAt
        self.publishedAt = publishedAt
        self.installs = installs
    }
}

public struct PluginRegistryListResponsePayloadIndex: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var registry: PluginRegistryListResponsePayloadIndexRegistry
    public var categories: [PluginRegistryListResponsePayloadIndexCategory]
    public var plugins: [PluginRegistryListResponsePayloadIndexPlugin]
    public var featured: [String]
    public var generatedAt: String

    public init(schemaVersion: Int, registry: PluginRegistryListResponsePayloadIndexRegistry, categories: [PluginRegistryListResponsePayloadIndexCategory], plugins: [PluginRegistryListResponsePayloadIndexPlugin], featured: [String], generatedAt: String) {
        self.schemaVersion = schemaVersion
        self.registry = registry
        self.categories = categories
        self.plugins = plugins
        self.featured = featured
        self.generatedAt = generatedAt
    }
}

public struct PluginRegistryListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var index: PluginRegistryListResponsePayloadIndex

    public init(requestId: String, index: PluginRegistryListResponsePayloadIndex) {
        self.requestId = requestId
        self.index = index
    }
}

public struct PluginRegistryListResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.registry.list.response"
    public var payload: PluginRegistryListResponsePayload

    public init(payload: PluginRegistryListResponsePayload) {
        self.payload = payload
    }
}

public struct PluginReloadRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.reload.request"
    public var requestId: String
    public var pluginId: String

    public init(requestId: String, pluginId: String) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginReloadResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.reload.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginRemoveRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.remove.request"
    public var requestId: String
    public var pluginId: String

    public init(requestId: String, pluginId: String) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginRemoveResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct PluginRemoveResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.remove.response"
    public var payload: PluginRemoveResponsePayload

    public init(payload: PluginRemoveResponsePayload) {
        self.payload = payload
    }
}

public struct PluginRpcClosedPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var error: String?

    public init(subscriptionId: String, error: String? = nil) {
        self.subscriptionId = subscriptionId
        self.error = error
    }
}

public struct PluginRpcClosed: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.closed"
    public var payload: PluginRpcClosedPayload

    public init(payload: PluginRpcClosedPayload) {
        self.payload = payload
    }
}

public struct PluginRpcEventPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var event: JSONValue

    public init(subscriptionId: String, event: JSONValue) {
        self.subscriptionId = subscriptionId
        self.event = event
    }
}

public struct PluginRpcEvent: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.event"
    public var payload: PluginRpcEventPayload

    public init(payload: PluginRpcEventPayload) {
        self.payload = payload
    }
}

public struct PluginRpcInvokeRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.invoke.request"
    public var requestId: String
    public var pluginId: String
    public var method: String
    public var input: JSONValue?

    public init(requestId: String, pluginId: String, method: String, input: JSONValue? = nil) {
        self.requestId = requestId
        self.pluginId = pluginId
        self.method = method
        self.input = input
    }
}

public struct PluginRpcInvokeResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var output: JSONValue?

    public init(requestId: String, output: JSONValue? = nil) {
        self.requestId = requestId
        self.output = output
    }
}

public struct PluginRpcInvokeResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.invoke.response"
    public var payload: PluginRpcInvokeResponsePayload

    public init(payload: PluginRpcInvokeResponsePayload) {
        self.payload = payload
    }
}

public struct PluginRpcSubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.subscribe.request"
    public var requestId: String
    public var pluginId: String
    public var method: String
    public var input: JSONValue

    public init(requestId: String, pluginId: String, method: String, input: JSONValue) {
        self.requestId = requestId
        self.pluginId = pluginId
        self.method = method
        self.input = input
    }
}

public struct PluginRpcSubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.rpc.subscribe.response"
    public var payload: BrowserHostRegisterResponsePayload

    public init(payload: BrowserHostRegisterResponsePayload) {
        self.payload = payload
    }
}

public struct PluginSetRequiredRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.set_required.request"
    public var requestId: String
    public var pluginId: String
    public var required: Bool

    public init(requestId: String, pluginId: String, required: Bool) {
        self.requestId = requestId
        self.pluginId = pluginId
        self.required = required
    }
}

public struct PluginSetRequiredResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.set_required.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginSourceInstallRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.install.request"
    public var requestId: String
    public var source: String
    public var id: String?
    public var ref: String?
    public var pluginPath: String?

    public init(requestId: String, source: String, id: String? = nil, ref: String? = nil, pluginPath: String? = nil) {
        self.requestId = requestId
        self.source = source
        self.id = id
        self.ref = ref
        self.pluginPath = pluginPath
    }
}

public struct PluginSourceInstallResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.install.response"
    public var payload: PluginDirectoryInstallResponsePayload

    public init(payload: PluginDirectoryInstallResponsePayload) {
        self.payload = payload
    }
}

public struct PluginSourceStatusItem: Codable, Sendable, Equatable {
    public var id: String
    public var source: String
    public var npm: PluginDirectoryInstallResponsePayloadPluginNpm?
    public var installation: PluginDirectoryInstallResponsePayloadPluginInstallation?
    public var path: String
    public var remote: String?
    public var ref: String?
    public var currentCommit: String?
    public var latestCommit: String?
    public var commitsBehind: Int?
    public var updateAvailable: Bool?

    public init(id: String, source: String, npm: PluginDirectoryInstallResponsePayloadPluginNpm? = nil, installation: PluginDirectoryInstallResponsePayloadPluginInstallation? = nil, path: String, remote: String? = nil, ref: String? = nil, currentCommit: String? = nil, latestCommit: String? = nil, commitsBehind: Int? = nil, updateAvailable: Bool? = nil) {
        self.id = id
        self.source = source
        self.npm = npm
        self.installation = installation
        self.path = path
        self.remote = remote
        self.ref = ref
        self.currentCommit = currentCommit
        self.latestCommit = latestCommit
        self.commitsBehind = commitsBehind
        self.updateAvailable = updateAvailable
    }
}

public struct PluginSourceStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.status.request"
    public var requestId: String
    public var pluginId: String?

    public init(requestId: String, pluginId: String? = nil) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginSourceStatusResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginSourceStatusItem]

    public init(requestId: String, plugins: [PluginSourceStatusItem]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginSourceStatusResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.status.response"
    public var payload: PluginSourceStatusResponsePayload

    public init(payload: PluginSourceStatusResponsePayload) {
        self.payload = payload
    }
}

public struct PluginSourceUpdateItem: Codable, Sendable, Equatable {
    public var id: String
    public var previousCommit: String
    public var currentCommit: String
    public var commits: Int
    public var updated: Bool

    public init(id: String, previousCommit: String, currentCommit: String, commits: Int, updated: Bool) {
        self.id = id
        self.previousCommit = previousCommit
        self.currentCommit = currentCommit
        self.commits = commits
        self.updated = updated
    }
}

public struct PluginSourceUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.request"
    public var requestId: String
    public var pluginId: String?

    public init(requestId: String, pluginId: String? = nil) {
        self.requestId = requestId
        self.pluginId = pluginId
    }
}

public struct PluginSourceUpdateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginSourceUpdateItem]

    public init(requestId: String, plugins: [PluginSourceUpdateItem]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginSourceUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.response"
    public var payload: PluginSourceUpdateResponsePayload

    public init(payload: PluginSourceUpdateResponsePayload) {
        self.payload = payload
    }
}

public struct PluginUpdateApplyRequestProposalExpected: Codable, Sendable, Equatable {
    public var identity: PluginDirectoryInstallResponsePayloadPluginInstallationIdentity
    public var installationRoot: String
    public var revision: String

    public init(identity: PluginDirectoryInstallResponsePayloadPluginInstallationIdentity, installationRoot: String, revision: String) {
        self.identity = identity
        self.installationRoot = installationRoot
        self.revision = revision
    }
}

public struct PluginUpdateApplyRequestProposalTargetGit: Codable, Sendable, Equatable {
    public var kind: String = "git"
    public var commit: String

    public init(commit: String) {
        self.commit = commit
    }
}

public struct PluginUpdateApplyRequestProposalTargetNpm: Codable, Sendable, Equatable {
    public var kind: String = "npm"
    public var version: String
    public var resolved: String
    public var integrity: String

    public init(version: String, resolved: String, integrity: String) {
        self.version = version
        self.resolved = resolved
        self.integrity = integrity
    }
}

public enum PluginUpdateApplyRequestProposalTarget: Codable, Sendable, Equatable {
    case git(PluginUpdateApplyRequestProposalTargetGit)
    case npm(PluginUpdateApplyRequestProposalTargetNpm)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "git":
            if let v = try? PluginUpdateApplyRequestProposalTargetGit(from: decoder) { self = .git(v) } else { self = .unrecognized(raw) }
        case "npm":
            if let v = try? PluginUpdateApplyRequestProposalTargetNpm(from: decoder) { self = .npm(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .git(let v): try v.encode(to: encoder)
        case .npm(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PluginUpdateApplyRequestProposal: Codable, Sendable, Equatable {
    public var id: String
    public var expected: PluginUpdateApplyRequestProposalExpected
    public var target: PluginUpdateApplyRequestProposalTarget

    public init(id: String, expected: PluginUpdateApplyRequestProposalExpected, target: PluginUpdateApplyRequestProposalTarget) {
        self.id = id
        self.expected = expected
        self.target = target
    }
}

public struct PluginUpdateApplyRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.apply.request"
    public var requestId: String
    public var proposals: [PluginUpdateApplyRequestProposal]

    public init(requestId: String, proposals: [PluginUpdateApplyRequestProposal]) {
        self.requestId = requestId
        self.proposals = proposals
    }
}

public struct PluginUpdateApplyResponsePayloadPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var outcome: String
    public var plugin: PluginDirectoryInstallResponsePayloadPlugin?
    public var error: String?
    public var warning: String?

    public init(id: String, outcome: String, plugin: PluginDirectoryInstallResponsePayloadPlugin? = nil, error: String? = nil, warning: String? = nil) {
        self.id = id
        self.outcome = outcome
        self.plugin = plugin
        self.error = error
        self.warning = warning
    }
}

public struct PluginUpdateApplyResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginUpdateApplyResponsePayloadPlugin]

    public init(requestId: String, plugins: [PluginUpdateApplyResponsePayloadPlugin]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginUpdateApplyResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.apply.response"
    public var payload: PluginUpdateApplyResponsePayload

    public init(payload: PluginUpdateApplyResponsePayload) {
        self.payload = payload
    }
}

public struct PluginUpdatePreviewRequestTargetGit: Codable, Sendable, Equatable {
    public var kind: String = "git"
    public var ref: String

    public init(ref: String) {
        self.ref = ref
    }
}

public struct PluginUpdatePreviewRequestTargetNpm: Codable, Sendable, Equatable {
    public var kind: String = "npm"
    public var version: String

    public init(version: String) {
        self.version = version
    }
}

public enum PluginUpdatePreviewRequestTarget: Codable, Sendable, Equatable {
    case git(PluginUpdatePreviewRequestTargetGit)
    case npm(PluginUpdatePreviewRequestTargetNpm)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "git":
            if let v = try? PluginUpdatePreviewRequestTargetGit(from: decoder) { self = .git(v) } else { self = .unrecognized(raw) }
        case "npm":
            if let v = try? PluginUpdatePreviewRequestTargetNpm(from: decoder) { self = .npm(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .git(let v): try v.encode(to: encoder)
        case .npm(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PluginUpdatePreviewRequest: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.preview.request"
    public var requestId: String
    public var pluginId: String?
    public var target: PluginUpdatePreviewRequestTarget?

    public init(requestId: String, pluginId: String? = nil, target: PluginUpdatePreviewRequestTarget? = nil) {
        self.requestId = requestId
        self.pluginId = pluginId
        self.target = target
    }
}

public struct PluginUpdatePreviewResponsePayloadPlugin: Codable, Sendable, Equatable {
    public var id: String
    public var outcome: String
    public var current: PluginDirectoryInstallResponsePayloadPluginInstallation?
    public var target: PluginUpdateApplyRequestProposalTarget?
    public var links: [String]
    public var proposal: PluginUpdateApplyRequestProposal?
    public var error: String?

    public init(id: String, outcome: String, current: PluginDirectoryInstallResponsePayloadPluginInstallation? = nil, target: PluginUpdateApplyRequestProposalTarget? = nil, links: [String], proposal: PluginUpdateApplyRequestProposal? = nil, error: String? = nil) {
        self.id = id
        self.outcome = outcome
        self.current = current
        self.target = target
        self.links = links
        self.proposal = proposal
        self.error = error
    }
}

public struct PluginUpdatePreviewResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var plugins: [PluginUpdatePreviewResponsePayloadPlugin]

    public init(requestId: String, plugins: [PluginUpdatePreviewResponsePayloadPlugin]) {
        self.requestId = requestId
        self.plugins = plugins
    }
}

public struct PluginUpdatePreviewResponse: Codable, Sendable, Equatable {
    public var type: String = "plugin.source.update.preview.response"
    public var payload: PluginUpdatePreviewResponsePayload

    public init(payload: PluginUpdatePreviewResponsePayload) {
        self.payload = payload
    }
}

public struct PongMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var clientSentAt: Int?
    public var serverReceivedAt: Int
    public var serverSentAt: Int

    public init(requestId: String, clientSentAt: Int? = nil, serverReceivedAt: Int, serverSentAt: Int) {
        self.requestId = requestId
        self.clientSentAt = clientSentAt
        self.serverReceivedAt = serverReceivedAt
        self.serverSentAt = serverSentAt
    }
}

public struct PongMessage: Codable, Sendable, Equatable {
    public var type: String = "pong"
    public var payload: PongMessagePayload

    public init(payload: PongMessagePayload) {
        self.payload = payload
    }
}

public struct ProjectAddRequest: Codable, Sendable, Equatable {
    public var type: String = "project.add.request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct ProjectAddResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var project: FetchWorkspacesResponseMessagePayloadEmptyProject?
    public var error: String?
    public var errorCode: String?

    public init(requestId: String, project: FetchWorkspacesResponseMessagePayloadEmptyProject? = nil, error: String? = nil, errorCode: String? = nil) {
        self.requestId = requestId
        self.project = project
        self.error = error
        self.errorCode = errorCode
    }
}

public struct ProjectAddResponse: Codable, Sendable, Equatable {
    public var type: String = "project.add.response"
    public var payload: ProjectAddResponsePayload

    public init(payload: ProjectAddResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectCheckoutLiteGitNonPaseoPayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var isGit: Bool
    public var currentBranch: String?
    public var remoteUrl: String?
    public var worktreeRoot: String?
    public var isPaseoOwnedWorktree: Bool
    public var mainRepoRoot: String?

    public init(cwd: String, isGit: Bool, currentBranch: String? = nil, remoteUrl: String? = nil, worktreeRoot: String? = nil, isPaseoOwnedWorktree: Bool, mainRepoRoot: String? = nil) {
        self.cwd = cwd
        self.isGit = isGit
        self.currentBranch = currentBranch
        self.remoteUrl = remoteUrl
        self.worktreeRoot = worktreeRoot
        self.isPaseoOwnedWorktree = isPaseoOwnedWorktree
        self.mainRepoRoot = mainRepoRoot
    }
}

public struct ProjectCheckoutLiteGitPaseoPayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var isGit: Bool
    public var currentBranch: String?
    public var remoteUrl: String?
    public var worktreeRoot: String?
    public var isPaseoOwnedWorktree: Bool
    public var mainRepoRoot: String

    public init(cwd: String, isGit: Bool, currentBranch: String? = nil, remoteUrl: String? = nil, worktreeRoot: String? = nil, isPaseoOwnedWorktree: Bool, mainRepoRoot: String) {
        self.cwd = cwd
        self.isGit = isGit
        self.currentBranch = currentBranch
        self.remoteUrl = remoteUrl
        self.worktreeRoot = worktreeRoot
        self.isPaseoOwnedWorktree = isPaseoOwnedWorktree
        self.mainRepoRoot = mainRepoRoot
    }
}

public struct ProjectCheckoutLiteNotGitPayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var isGit: Bool
    public var currentBranch: JSONValue
    public var remoteUrl: JSONValue
    public var worktreeRoot: JSONValue?
    public var isPaseoOwnedWorktree: Bool
    public var mainRepoRoot: JSONValue

    public init(cwd: String, isGit: Bool, currentBranch: JSONValue, remoteUrl: JSONValue, worktreeRoot: JSONValue? = nil, isPaseoOwnedWorktree: Bool, mainRepoRoot: JSONValue) {
        self.cwd = cwd
        self.isGit = isGit
        self.currentBranch = currentBranch
        self.remoteUrl = remoteUrl
        self.worktreeRoot = worktreeRoot
        self.isPaseoOwnedWorktree = isPaseoOwnedWorktree
        self.mainRepoRoot = mainRepoRoot
    }
}

public struct ProjectCreateDirectoryRequest: Codable, Sendable, Equatable {
    public var type: String = "project.create_directory.request"
    public var parentPath: String
    public var name: String
    public var requestId: String

    public init(parentPath: String, name: String, requestId: String) {
        self.parentPath = parentPath
        self.name = name
        self.requestId = requestId
    }
}

public struct ProjectCreateDirectoryResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var directoryPath: String?
    public var project: FetchWorkspacesResponseMessagePayloadEmptyProject?
    public var error: String?
    public var errorCode: String?

    public init(requestId: String, directoryPath: String? = nil, project: FetchWorkspacesResponseMessagePayloadEmptyProject? = nil, error: String? = nil, errorCode: String? = nil) {
        self.requestId = requestId
        self.directoryPath = directoryPath
        self.project = project
        self.error = error
        self.errorCode = errorCode
    }
}

public struct ProjectCreateDirectoryResponse: Codable, Sendable, Equatable {
    public var type: String = "project.create_directory.response"
    public var payload: ProjectCreateDirectoryResponsePayload

    public init(payload: ProjectCreateDirectoryResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectGithubCloneRequest: Codable, Sendable, Equatable {
    public var type: String = "project.github.clone.request"
    public var repo: String
    public var cloneProtocol: String?
    public var targetDirectory: String
    public var requestId: String

    public init(repo: String, cloneProtocol: String? = nil, targetDirectory: String, requestId: String) {
        self.repo = repo
        self.cloneProtocol = cloneProtocol
        self.targetDirectory = targetDirectory
        self.requestId = requestId
    }
}

public struct ProjectGithubCloneResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var repo: String
    public var checkoutPath: String?
    public var project: FetchWorkspacesResponseMessagePayloadEmptyProject?
    public var error: String?

    public init(requestId: String, repo: String, checkoutPath: String? = nil, project: FetchWorkspacesResponseMessagePayloadEmptyProject? = nil, error: String? = nil) {
        self.requestId = requestId
        self.repo = repo
        self.checkoutPath = checkoutPath
        self.project = project
        self.error = error
    }
}

public struct ProjectGithubCloneResponse: Codable, Sendable, Equatable {
    public var type: String = "project.github.clone.response"
    public var payload: ProjectGithubCloneResponsePayload

    public init(payload: ProjectGithubCloneResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectIconGetRequest: Codable, Sendable, Equatable {
    public var type: String = "project.icon.get.request"
    public var projectId: String
    public var requestId: String

    public init(projectId: String, requestId: String) {
        self.projectId = projectId
        self.requestId = requestId
    }
}

public struct ProjectIconGetResponsePayload: Codable, Sendable, Equatable {
    public var projectId: String
    public var icon: CreateAgentRequestMessageImage?
    public var error: String?
    public var requestId: String

    public init(projectId: String, icon: CreateAgentRequestMessageImage? = nil, error: String? = nil, requestId: String) {
        self.projectId = projectId
        self.icon = icon
        self.error = error
        self.requestId = requestId
    }
}

public struct ProjectIconGetResponse: Codable, Sendable, Equatable {
    public var type: String = "project.icon.get.response"
    public var payload: ProjectIconGetResponsePayload

    public init(payload: ProjectIconGetResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectIconRequest: Codable, Sendable, Equatable {
    public var type: String = "project_icon_request"
    public var cwd: String
    public var requestId: String

    public init(cwd: String, requestId: String) {
        self.cwd = cwd
        self.requestId = requestId
    }
}

public struct ProjectIconResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var icon: CreateAgentRequestMessageImage?
    public var error: String?
    public var requestId: String

    public init(cwd: String, icon: CreateAgentRequestMessageImage? = nil, error: String? = nil, requestId: String) {
        self.cwd = cwd
        self.icon = icon
        self.error = error
        self.requestId = requestId
    }
}

public struct ProjectIconResponse: Codable, Sendable, Equatable {
    public var type: String = "project_icon_response"
    public var payload: ProjectIconResponsePayload

    public init(payload: ProjectIconResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectIconSetRequestSourceAutomatic: Codable, Sendable, Equatable {
    public var type: String = "automatic"

    public init() {
    }
}

public struct ProjectIconSetRequestSourceUpload: Codable, Sendable, Equatable {
    public var type: String = "upload"
    public var data: String

    public init(data: String) {
        self.data = data
    }
}

public enum ProjectIconSetRequestSource: Codable, Sendable, Equatable {
    case automatic(ProjectIconSetRequestSourceAutomatic)
    case upload(ProjectIconSetRequestSourceUpload)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "automatic":
            if let v = try? ProjectIconSetRequestSourceAutomatic(from: decoder) { self = .automatic(v) } else { self = .unrecognized(raw) }
        case "upload":
            if let v = try? ProjectIconSetRequestSourceUpload(from: decoder) { self = .upload(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .automatic(let v): try v.encode(to: encoder)
        case .upload(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ProjectIconSetRequest: Codable, Sendable, Equatable {
    public var type: String = "project.icon.set.request"
    public var projectId: String
    public var source: ProjectIconSetRequestSource
    public var requestId: String

    public init(projectId: String, source: ProjectIconSetRequestSource, requestId: String) {
        self.projectId = projectId
        self.source = source
        self.requestId = requestId
    }
}

public struct ProjectIconSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var projectId: String
    public var accepted: Bool
    public var error: String?

    public init(requestId: String, projectId: String, accepted: Bool, error: String? = nil) {
        self.requestId = requestId
        self.projectId = projectId
        self.accepted = accepted
        self.error = error
    }
}

public struct ProjectIconSetResponse: Codable, Sendable, Equatable {
    public var type: String = "project.icon.set.response"
    public var payload: ProjectIconSetResponsePayload

    public init(payload: ProjectIconSetResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectListRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "project.list.request"
    public var requestId: String
    public var sync: FetchAgentsRequestMessageSync?

    public init(requestId: String, sync: FetchAgentsRequestMessageSync? = nil) {
        self.requestId = requestId
        self.sync = sync
    }
}

public struct ProjectListResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var projects: [FetchWorkspacesResponseMessagePayloadEmptyProject]
    public var sync: FetchAgentsResponseMessagePayloadSync?

    public init(requestId: String, projects: [FetchWorkspacesResponseMessagePayloadEmptyProject], sync: FetchAgentsResponseMessagePayloadSync? = nil) {
        self.requestId = requestId
        self.projects = projects
        self.sync = sync
    }
}

public struct ProjectListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "project.list.response"
    public var payload: ProjectListResponseMessagePayload

    public init(payload: ProjectListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProjectRemoveBlockedWorkspace: Codable, Sendable, Equatable {
    public var workspaceId: String
    public var warnings: [PaseoWorktreeArchiveResponsePayloadWarning]

    public init(workspaceId: String, warnings: [PaseoWorktreeArchiveResponsePayloadWarning]) {
        self.workspaceId = workspaceId
        self.warnings = warnings
    }
}

public struct ProjectRemoveRequest: Codable, Sendable, Equatable {
    public var type: String = "project.remove.request"
    public var projectId: String
    public var force: Bool?
    public var requestId: String

    public init(projectId: String, force: Bool? = nil, requestId: String) {
        self.projectId = projectId
        self.force = force
        self.requestId = requestId
    }
}

public struct ProjectRemoveResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var projectId: String
    public var accepted: Bool
    public var removedWorkspaceIds: [String]?
    public var error: String?
    public var blocked: [ProjectRemoveBlockedWorkspace]?

    public init(requestId: String, projectId: String, accepted: Bool, removedWorkspaceIds: [String]? = nil, error: String? = nil, blocked: [ProjectRemoveBlockedWorkspace]? = nil) {
        self.requestId = requestId
        self.projectId = projectId
        self.accepted = accepted
        self.removedWorkspaceIds = removedWorkspaceIds
        self.error = error
        self.blocked = blocked
    }
}

public struct ProjectRemoveResponse: Codable, Sendable, Equatable {
    public var type: String = "project.remove.response"
    public var payload: ProjectRemoveResponsePayload

    public init(payload: ProjectRemoveResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectRenameRequest: Codable, Sendable, Equatable {
    public var type: String = "project.rename.request"
    public var projectId: String
    public var customName: String?
    public var requestId: String

    public init(projectId: String, customName: String? = nil, requestId: String) {
        self.projectId = projectId
        self.customName = customName
        self.requestId = requestId
    }
}

public struct ProjectRenameResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var projectId: String
    public var accepted: Bool
    public var customName: String?
    public var error: String?

    public init(requestId: String, projectId: String, accepted: Bool, customName: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.projectId = projectId
        self.accepted = accepted
        self.customName = customName
        self.error = error
    }
}

public struct ProjectRenameResponse: Codable, Sendable, Equatable {
    public var type: String = "project.rename.response"
    public var payload: ProjectRenameResponsePayload

    public init(payload: ProjectRenameResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectSuggestion: Codable, Sendable, Equatable {
    public var rootPath: String
    public var displayName: String
    public var sessionCount: Int
    public var providerIds: [String]
    public var lastActivityAt: String

    public init(rootPath: String, displayName: String, sessionCount: Int, providerIds: [String], lastActivityAt: String) {
        self.rootPath = rootPath
        self.displayName = displayName
        self.sessionCount = sessionCount
        self.providerIds = providerIds
        self.lastActivityAt = lastActivityAt
    }
}

public struct ProjectSuggestionsRequest: Codable, Sendable, Equatable {
    public var type: String = "project.suggestions.request"
    public var requestId: String
    public var providers: [String]?
    public var since: String?
    public var limit: Int?

    public init(requestId: String, providers: [String]? = nil, since: String? = nil, limit: Int? = nil) {
        self.requestId = requestId
        self.providers = providers
        self.since = since
        self.limit = limit
    }
}

public struct ProjectSuggestionsResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var suggestions: [ProjectSuggestion]
    public var providerErrors: [FetchRecentProviderSessionsResponseMessagePayloadProviderError]

    public init(requestId: String, suggestions: [ProjectSuggestion], providerErrors: [FetchRecentProviderSessionsResponseMessagePayloadProviderError]) {
        self.requestId = requestId
        self.suggestions = suggestions
        self.providerErrors = providerErrors
    }
}

public struct ProjectSuggestionsResponse: Codable, Sendable, Equatable {
    public var type: String = "project.suggestions.response"
    public var payload: ProjectSuggestionsResponsePayload

    public init(payload: ProjectSuggestionsResponsePayload) {
        self.payload = payload
    }
}

public struct ProjectUpdateMessagePayloadUpsert: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "upsert"
    public var project: FetchWorkspacesResponseMessagePayloadEmptyProject
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, project: FetchWorkspacesResponseMessagePayloadEmptyProject, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.project = project
        self.generation = generation
        self.seq = seq
    }
}

public struct ProjectUpdateMessagePayloadRemove: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "remove"
    public var projectId: String
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, projectId: String, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.projectId = projectId
        self.generation = generation
        self.seq = seq
    }
}

public enum ProjectUpdateMessagePayload: Codable, Sendable, Equatable {
    case upsert(ProjectUpdateMessagePayloadUpsert)
    case remove(ProjectUpdateMessagePayloadRemove)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "upsert":
            if let v = try? ProjectUpdateMessagePayloadUpsert(from: decoder) { self = .upsert(v) } else { self = .unrecognized(raw) }
        case "remove":
            if let v = try? ProjectUpdateMessagePayloadRemove(from: decoder) { self = .remove(v) } else { self = .unrecognized(raw) }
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

public struct ProjectUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "project.update"
    public var payload: ProjectUpdateMessagePayload

    public init(payload: ProjectUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderControlsListRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.controls.list.request"
    public var draftConfig: ListCommandsRequestDraftConfig
    public var requestId: String

    public init(draftConfig: ListCommandsRequestDraftConfig, requestId: String) {
        self.draftConfig = draftConfig
        self.requestId = requestId
    }
}

public struct ProviderControlsListResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var controls: [AgentSnapshotControl]?
    public var options: [String: JSONValue]?
    public var error: String?
    public var fetchedAt: String
    public var requestId: String

    public init(provider: String, controls: [AgentSnapshotControl]? = nil, options: [String: JSONValue]? = nil, error: String? = nil, fetchedAt: String, requestId: String) {
        self.provider = provider
        self.controls = controls
        self.options = options
        self.error = error
        self.fetchedAt = fetchedAt
        self.requestId = requestId
    }
}

public struct ProviderControlsListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.controls.list.response"
    public var payload: ProviderControlsListResponseMessagePayload

    public init(payload: ProviderControlsListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderDiagnosticRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider_diagnostic_request"
    public var provider: String
    public var requestId: String

    public init(provider: String, requestId: String) {
        self.provider = provider
        self.requestId = requestId
    }
}

public struct ProviderDiagnosticResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var diagnostic: String
    public var requestId: String

    public init(provider: String, diagnostic: String, requestId: String) {
        self.provider = provider
        self.diagnostic = diagnostic
        self.requestId = requestId
    }
}

public struct ProviderDiagnosticResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider_diagnostic_response"
    public var payload: ProviderDiagnosticResponseMessagePayload

    public init(payload: ProviderDiagnosticResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationCheckUpdatesRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.check_updates.request"
    public var provider: String
    public var refresh: Bool?
    public var requestId: String

    public init(provider: String, refresh: Bool? = nil, requestId: String) {
        self.provider = provider
        self.refresh = refresh
        self.requestId = requestId
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckCurrent: Codable, Sendable, Equatable {
    public var status: String = "current"

    public init() {
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckAvailable: Codable, Sendable, Equatable {
    public var status: String = "available"
    public var versions: [String]?
    public var message: String?

    public init(versions: [String]? = nil, message: String? = nil) {
        self.versions = versions
        self.message = message
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckUnknown: Codable, Sendable, Equatable {
    public var status: String = "unknown"
    public var message: String?

    public init(message: String? = nil) {
        self.message = message
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckError: Codable, Sendable, Equatable {
    public var status: String = "error"
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public enum ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheck: Codable, Sendable, Equatable {
    case current(ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckCurrent)
    case available(ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckAvailable)
    case unknown(ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckUnknown)
    case error(ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "current":
            if let v = try? ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckCurrent(from: decoder) { self = .current(v) } else { self = .unrecognized(raw) }
        case "available":
            if let v = try? ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckAvailable(from: decoder) { self = .available(v) } else { self = .unrecognized(raw) }
        case "unknown":
            if let v = try? ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckUnknown(from: decoder) { self = .unknown(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .current(let v): try v.encode(to: encoder)
        case .available(let v): try v.encode(to: encoder)
        case .unknown(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var updateCheck: ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheck?
    public var error: String?
    public var requestId: String

    public init(provider: String, updateCheck: ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheck? = nil, error: String? = nil, requestId: String) {
        self.provider = provider
        self.updateCheck = updateCheck
        self.error = error
        self.requestId = requestId
    }
}

public struct ProviderInstallationCheckUpdatesResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.check_updates.response"
    public var payload: ProviderInstallationCheckUpdatesResponseMessagePayload

    public init(payload: ProviderInstallationCheckUpdatesResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationInspectRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.inspect.request"
    public var provider: String
    public var refresh: Bool?
    public var requestId: String

    public init(provider: String, refresh: Bool? = nil, requestId: String) {
        self.provider = provider
        self.refresh = refresh
        self.requestId = requestId
    }
}

public struct ProviderInstallationInspectResponseMessagePayloadInstallationInspectionInstalled: Codable, Sendable, Equatable {
    public var status: String = "installed"
    public var version: String?

    public init(version: String? = nil) {
        self.version = version
    }
}

public struct ProviderInstallationInspectResponseMessagePayloadInstallationInspectionNotInstalled: Codable, Sendable, Equatable {
    public var status: String = "not_installed"

    public init() {
    }
}

public enum ProviderInstallationInspectResponseMessagePayloadInstallationInspection: Codable, Sendable, Equatable {
    case installed(ProviderInstallationInspectResponseMessagePayloadInstallationInspectionInstalled)
    case notInstalled(ProviderInstallationInspectResponseMessagePayloadInstallationInspectionNotInstalled)
    case error(ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "installed":
            if let v = try? ProviderInstallationInspectResponseMessagePayloadInstallationInspectionInstalled(from: decoder) { self = .installed(v) } else { self = .unrecognized(raw) }
        case "not_installed":
            if let v = try? ProviderInstallationInspectResponseMessagePayloadInstallationInspectionNotInstalled(from: decoder) { self = .notInstalled(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheckError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .installed(let v): try v.encode(to: encoder)
        case .notInstalled(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ProviderInstallationInspectResponseMessagePayloadInstallation: Codable, Sendable, Equatable {
    public var installUrl: String?
    public var updateUrl: String?
    public var inspection: ProviderInstallationInspectResponseMessagePayloadInstallationInspection?
    public var canUpdate: Bool?

    public init(installUrl: String? = nil, updateUrl: String? = nil, inspection: ProviderInstallationInspectResponseMessagePayloadInstallationInspection? = nil, canUpdate: Bool? = nil) {
        self.installUrl = installUrl
        self.updateUrl = updateUrl
        self.inspection = inspection
        self.canUpdate = canUpdate
    }
}

public struct ProviderInstallationInspectResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var installation: ProviderInstallationInspectResponseMessagePayloadInstallation?
    public var error: String?
    public var requestId: String

    public init(provider: String, installation: ProviderInstallationInspectResponseMessagePayloadInstallation? = nil, error: String? = nil, requestId: String) {
        self.provider = provider
        self.installation = installation
        self.error = error
        self.requestId = requestId
    }
}

public struct ProviderInstallationInspectResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.inspect.response"
    public var payload: ProviderInstallationInspectResponseMessagePayload

    public init(payload: ProviderInstallationInspectResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationUpdateClearedMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var provider: String
    public var operationId: String

    public init(subscriptionId: String? = nil, provider: String, operationId: String) {
        self.subscriptionId = subscriptionId
        self.provider = provider
        self.operationId = operationId
    }
}

public struct ProviderInstallationUpdateClearedMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.cleared"
    public var payload: ProviderInstallationUpdateClearedMessagePayload

    public init(payload: ProviderInstallationUpdateClearedMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationUpdateOperationRunning: Codable, Sendable, Equatable {
    public var status: String = "running"
    public var id: String
    public var startedAt: String

    public init(id: String, startedAt: String) {
        self.id = id
        self.startedAt = startedAt
    }
}

public struct ProviderInstallationUpdateOperationSucceeded: Codable, Sendable, Equatable {
    public var status: String = "succeeded"
    public var id: String
    public var startedAt: String
    public var finishedAt: String
    public var message: String?

    public init(id: String, startedAt: String, finishedAt: String, message: String? = nil) {
        self.id = id
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        self.message = message
    }
}

public struct ProviderInstallationUpdateOperationFailed: Codable, Sendable, Equatable {
    public var status: String = "failed"
    public var id: String
    public var startedAt: String
    public var finishedAt: String
    public var message: String

    public init(id: String, startedAt: String, finishedAt: String, message: String) {
        self.id = id
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        self.message = message
    }
}

public enum ProviderInstallationUpdateOperation: Codable, Sendable, Equatable {
    case running(ProviderInstallationUpdateOperationRunning)
    case succeeded(ProviderInstallationUpdateOperationSucceeded)
    case failed(ProviderInstallationUpdateOperationFailed)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "running":
            if let v = try? ProviderInstallationUpdateOperationRunning(from: decoder) { self = .running(v) } else { self = .unrecognized(raw) }
        case "succeeded":
            if let v = try? ProviderInstallationUpdateOperationSucceeded(from: decoder) { self = .succeeded(v) } else { self = .unrecognized(raw) }
        case "failed":
            if let v = try? ProviderInstallationUpdateOperationFailed(from: decoder) { self = .failed(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .running(let v): try v.encode(to: encoder)
        case .succeeded(let v): try v.encode(to: encoder)
        case .failed(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ProviderInstallationUpdateOutput: Codable, Sendable, Equatable {
    public var type: String
    public var text: String

    public init(type: String, text: String) {
        self.type = type
        self.text = text
    }
}

public struct ProviderInstallationUpdateProgressMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var provider: String
    public var operation: ProviderInstallationUpdateOperation
    public var output: [ProviderInstallationUpdateOutput]

    public init(subscriptionId: String? = nil, provider: String, operation: ProviderInstallationUpdateOperation, output: [ProviderInstallationUpdateOutput]) {
        self.subscriptionId = subscriptionId
        self.provider = provider
        self.operation = operation
        self.output = output
    }
}

public struct ProviderInstallationUpdateProgressMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.progress"
    public var payload: ProviderInstallationUpdateProgressMessagePayload

    public init(payload: ProviderInstallationUpdateProgressMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationUpdateRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.request"
    public var provider: String
    public var requestId: String

    public init(provider: String, requestId: String) {
        self.provider = provider
        self.requestId = requestId
    }
}

public struct ProviderInstallationUpdateResponseMessagePayloadUpdate: Codable, Sendable, Equatable {
    public var operation: ProviderInstallationUpdateOperation
    public var output: [ProviderInstallationUpdateOutput]
    public var truncated: Bool?

    public init(operation: ProviderInstallationUpdateOperation, output: [ProviderInstallationUpdateOutput], truncated: Bool? = nil) {
        self.operation = operation
        self.output = output
        self.truncated = truncated
    }
}

public struct ProviderInstallationUpdateResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var update: ProviderInstallationUpdateResponseMessagePayloadUpdate?
    public var error: String?
    public var requestId: String

    public init(provider: String, update: ProviderInstallationUpdateResponseMessagePayloadUpdate? = nil, error: String? = nil, requestId: String) {
        self.provider = provider
        self.update = update
        self.error = error
        self.requestId = requestId
    }
}

public struct ProviderInstallationUpdateResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.response"
    public var payload: ProviderInstallationUpdateResponseMessagePayload

    public init(payload: ProviderInstallationUpdateResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderInstallationUpdateSubscribeRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.subscribe.request"
    public var provider: String
    public var requestId: String

    public init(provider: String, requestId: String) {
        self.provider = provider
        self.requestId = requestId
    }
}

public struct ProviderInstallationUpdateSubscribeResponseMessagePayload: Codable, Sendable, Equatable {
    public var provider: String
    public var subscriptionId: String?
    public var update: ProviderInstallationUpdateResponseMessagePayloadUpdate?
    public var error: String?
    public var requestId: String

    public init(provider: String, subscriptionId: String? = nil, update: ProviderInstallationUpdateResponseMessagePayloadUpdate? = nil, error: String? = nil, requestId: String) {
        self.provider = provider
        self.subscriptionId = subscriptionId
        self.update = update
        self.error = error
        self.requestId = requestId
    }
}

public struct ProviderInstallationUpdateSubscribeResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.installation.update.subscribe.response"
    public var payload: ProviderInstallationUpdateSubscribeResponseMessagePayload

    public init(payload: ProviderInstallationUpdateSubscribeResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderSubagentDescriptorPayload: Codable, Sendable, Equatable {
    public var id: String
    public var parentAgentId: String
    public var parentSubagentId: String?
    public var provider: String
    public var title: String?
    public var description: String?
    public var status: String
    public var createdAt: String
    public var updatedAt: String
    public var toolCallId: String?
    public var cwd: String?
    public var subtitle: String?

    public init(id: String, parentAgentId: String, parentSubagentId: String? = nil, provider: String, title: String? = nil, description: String? = nil, status: String, createdAt: String, updatedAt: String, toolCallId: String? = nil, cwd: String? = nil, subtitle: String? = nil) {
        self.id = id
        self.parentAgentId = parentAgentId
        self.parentSubagentId = parentSubagentId
        self.provider = provider
        self.title = title
        self.description = description
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.toolCallId = toolCallId
        self.cwd = cwd
        self.subtitle = subtitle
    }
}

public struct ProviderSubagentListRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider_subagents.list.request"
    public var parentAgentId: String
    public var requestId: String

    public init(parentAgentId: String, requestId: String) {
        self.parentAgentId = parentAgentId
        self.requestId = requestId
    }
}

public struct ProviderSubagentListResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var parentAgentId: String
    public var subagents: [ProviderSubagentDescriptorPayload]
    public var error: String?

    public init(requestId: String, parentAgentId: String, subagents: [ProviderSubagentDescriptorPayload], error: String? = nil) {
        self.requestId = requestId
        self.parentAgentId = parentAgentId
        self.subagents = subagents
        self.error = error
    }
}

public struct ProviderSubagentListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider_subagents.list.response"
    public var payload: ProviderSubagentListResponseMessagePayload

    public init(payload: ProviderSubagentListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderSubagentTimelineRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider_subagents.timeline.get.request"
    public var parentAgentId: String
    public var subagentId: String
    public var requestId: String
    public var direction: String?
    public var cursor: FetchAgentTimelineRequestMessageCursor?
    public var limit: Int?

    public init(parentAgentId: String, subagentId: String, requestId: String, direction: String? = nil, cursor: FetchAgentTimelineRequestMessageCursor? = nil, limit: Int? = nil) {
        self.parentAgentId = parentAgentId
        self.subagentId = subagentId
        self.requestId = requestId
        self.direction = direction
        self.cursor = cursor
        self.limit = limit
    }
}

public struct ProviderSubagentTimelineResponseMessagePayloadRow: Codable, Sendable, Equatable {
    public var item: TimelineItem
    public var timestamp: String
    public var seq: Int
    public var seqStart: Int?
    public var seqEnd: Int?
    public var sourceSeqRanges: [TimelineEntrySourceSeqRange]?

    public init(item: TimelineItem, timestamp: String, seq: Int, seqStart: Int? = nil, seqEnd: Int? = nil, sourceSeqRanges: [TimelineEntrySourceSeqRange]? = nil) {
        self.item = item
        self.timestamp = timestamp
        self.seq = seq
        self.seqStart = seqStart
        self.seqEnd = seqEnd
        self.sourceSeqRanges = sourceSeqRanges
    }
}

public struct ProviderSubagentTimelineResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var parentAgentId: String
    public var subagentId: String
    public var provider: String?
    public var direction: String
    public var epoch: String
    public var projection: String = "projected"
    public var startCursor: FetchAgentTimelineRequestMessageCursor?
    public var endCursor: FetchAgentTimelineRequestMessageCursor?
    public var reset: Bool
    public var staleCursor: Bool
    public var gap: Bool
    public var window: FetchAgentTimelineResponseMessagePayloadWindow
    public var hasOlder: Bool
    public var hasNewer: Bool
    public var rows: [ProviderSubagentTimelineResponseMessagePayloadRow]
    public var error: String?

    public init(requestId: String, parentAgentId: String, subagentId: String, provider: String? = nil, direction: String, epoch: String, startCursor: FetchAgentTimelineRequestMessageCursor? = nil, endCursor: FetchAgentTimelineRequestMessageCursor? = nil, reset: Bool, staleCursor: Bool, gap: Bool, window: FetchAgentTimelineResponseMessagePayloadWindow, hasOlder: Bool, hasNewer: Bool, rows: [ProviderSubagentTimelineResponseMessagePayloadRow], error: String? = nil) {
        self.requestId = requestId
        self.parentAgentId = parentAgentId
        self.subagentId = subagentId
        self.provider = provider
        self.direction = direction
        self.epoch = epoch
        self.startCursor = startCursor
        self.endCursor = endCursor
        self.reset = reset
        self.staleCursor = staleCursor
        self.gap = gap
        self.window = window
        self.hasOlder = hasOlder
        self.hasNewer = hasNewer
        self.rows = rows
        self.error = error
    }
}

public struct ProviderSubagentTimelineResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider_subagents.timeline.get.response"
    public var payload: ProviderSubagentTimelineResponseMessagePayload

    public init(payload: ProviderSubagentTimelineResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderSubagentUpdateMessagePayloadUpsert: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "upsert"
    public var subagent: ProviderSubagentDescriptorPayload

    public init(subscriptionId: String? = nil, subagent: ProviderSubagentDescriptorPayload) {
        self.subscriptionId = subscriptionId
        self.subagent = subagent
    }
}

public struct ProviderSubagentUpdateMessagePayloadTimeline: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "timeline"
    public var parentAgentId: String
    public var subagentId: String
    public var provider: String
    public var item: TimelineItem
    public var timestamp: String
    public var seq: Int
    public var epoch: String

    public init(subscriptionId: String? = nil, parentAgentId: String, subagentId: String, provider: String, item: TimelineItem, timestamp: String, seq: Int, epoch: String) {
        self.subscriptionId = subscriptionId
        self.parentAgentId = parentAgentId
        self.subagentId = subagentId
        self.provider = provider
        self.item = item
        self.timestamp = timestamp
        self.seq = seq
        self.epoch = epoch
    }
}

public struct ProviderSubagentUpdateMessagePayloadRemove: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "remove"
    public var parentAgentId: String
    public var subagentId: String

    public init(subscriptionId: String? = nil, parentAgentId: String, subagentId: String) {
        self.subscriptionId = subscriptionId
        self.parentAgentId = parentAgentId
        self.subagentId = subagentId
    }
}

public enum ProviderSubagentUpdateMessagePayload: Codable, Sendable, Equatable {
    case upsert(ProviderSubagentUpdateMessagePayloadUpsert)
    case timeline(ProviderSubagentUpdateMessagePayloadTimeline)
    case remove(ProviderSubagentUpdateMessagePayloadRemove)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "upsert":
            if let v = try? ProviderSubagentUpdateMessagePayloadUpsert(from: decoder) { self = .upsert(v) } else { self = .unrecognized(raw) }
        case "timeline":
            if let v = try? ProviderSubagentUpdateMessagePayloadTimeline(from: decoder) { self = .timeline(v) } else { self = .unrecognized(raw) }
        case "remove":
            if let v = try? ProviderSubagentUpdateMessagePayloadRemove(from: decoder) { self = .remove(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .upsert(let v): try v.encode(to: encoder)
        case .timeline(let v): try v.encode(to: encoder)
        case .remove(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ProviderSubagentUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.provider_subagents.update"
    public var payload: ProviderSubagentUpdateMessagePayload

    public init(payload: ProviderSubagentUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct ProviderUsageBalance: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var shortLabel: String?
    public var used: Double?
    public var remaining: Double?
    public var limit: Double?
    public var unit: String
    public var resetsAt: String?
    public var tone: String?

    public init(id: String, label: String, shortLabel: String? = nil, used: Double? = nil, remaining: Double? = nil, limit: Double? = nil, unit: String, resetsAt: String? = nil, tone: String? = nil) {
        self.id = id
        self.label = label
        self.shortLabel = shortLabel
        self.used = used
        self.remaining = remaining
        self.limit = limit
        self.unit = unit
        self.resetsAt = resetsAt
        self.tone = tone
    }
}

public struct ProviderUsageDetail: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var value: String
    public var tone: String?

    public init(id: String, label: String, value: String, tone: String? = nil) {
        self.id = id
        self.label = label
        self.value = value
        self.tone = tone
    }
}

public struct ProviderUsageListRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.usage.list.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct ProviderUsageListResponseMessagePayloadProviderWindow: Codable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var shortLabel: String?
    public var summary: Bool?
    public var usedPct: Double?
    public var remainingPct: Double?
    public var resetsAt: String?
    public var durationSeconds: Double?
    public var runsOutAt: String?
    public var shortfallPct: Double?
    public var tone: String?

    public init(id: String, label: String, shortLabel: String? = nil, summary: Bool? = nil, usedPct: Double? = nil, remainingPct: Double? = nil, resetsAt: String? = nil, durationSeconds: Double? = nil, runsOutAt: String? = nil, shortfallPct: Double? = nil, tone: String? = nil) {
        self.id = id
        self.label = label
        self.shortLabel = shortLabel
        self.summary = summary
        self.usedPct = usedPct
        self.remainingPct = remainingPct
        self.resetsAt = resetsAt
        self.durationSeconds = durationSeconds
        self.runsOutAt = runsOutAt
        self.shortfallPct = shortfallPct
        self.tone = tone
    }
}

public struct ProviderUsageListResponseMessagePayloadProvider: Codable, Sendable, Equatable {
    public var providerId: String
    public var displayName: String
    public var status: String
    public var planLabel: String?
    public var sourceLabel: String?
    public var fetchedAt: String?
    public var nextRefreshAt: String?
    public var windows: [ProviderUsageListResponseMessagePayloadProviderWindow]
    public var balances: [ProviderUsageBalance]?
    public var details: [ProviderUsageDetail]?
    public var error: String?

    public init(providerId: String, displayName: String, status: String, planLabel: String? = nil, sourceLabel: String? = nil, fetchedAt: String? = nil, nextRefreshAt: String? = nil, windows: [ProviderUsageListResponseMessagePayloadProviderWindow], balances: [ProviderUsageBalance]? = nil, details: [ProviderUsageDetail]? = nil, error: String? = nil) {
        self.providerId = providerId
        self.displayName = displayName
        self.status = status
        self.planLabel = planLabel
        self.sourceLabel = sourceLabel
        self.fetchedAt = fetchedAt
        self.nextRefreshAt = nextRefreshAt
        self.windows = windows
        self.balances = balances
        self.details = details
        self.error = error
    }
}

public struct ProviderUsageListResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var fetchedAt: String
    public var providers: [ProviderUsageListResponseMessagePayloadProvider]

    public init(requestId: String, fetchedAt: String, providers: [ProviderUsageListResponseMessagePayloadProvider]) {
        self.requestId = requestId
        self.fetchedAt = fetchedAt
        self.providers = providers
    }
}

public struct ProviderUsageListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "provider.usage.list.response"
    public var payload: ProviderUsageListResponseMessagePayload

    public init(payload: ProviderUsageListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ProvidersSnapshotUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var cwd: String?
    public var entries: [GetProvidersSnapshotResponseMessagePayloadEntry]
    public var compactSnapshot: GetProvidersSnapshotResponseMessagePayloadCompactSnapshot?
    public var snapshotHash: String?
    public var fetchedAt: [String: String]?
    public var generatedAt: String

    public init(subscriptionId: String? = nil, cwd: String? = nil, entries: [GetProvidersSnapshotResponseMessagePayloadEntry], compactSnapshot: GetProvidersSnapshotResponseMessagePayloadCompactSnapshot? = nil, snapshotHash: String? = nil, fetchedAt: [String: String]? = nil, generatedAt: String) {
        self.subscriptionId = subscriptionId
        self.cwd = cwd
        self.entries = entries
        self.compactSnapshot = compactSnapshot
        self.snapshotHash = snapshotHash
        self.fetchedAt = fetchedAt
        self.generatedAt = generatedAt
    }
}

public struct ProvidersSnapshotUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "providers_snapshot_update"
    public var payload: ProvidersSnapshotUpdateMessagePayload

    public init(payload: ProvidersSnapshotUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct PullRequestTimelineItemReview: Codable, Sendable, Equatable {
    public var id: String?
    public var kind: String = "review"
    public var author: String?
    public var authorUrl: String?
    public var avatarUrl: String?
    public var body: String?
    public var createdAt: Double?
    public var url: String?
    public var reviewState: String?

    public init(id: String? = nil, author: String? = nil, authorUrl: String? = nil, avatarUrl: String? = nil, body: String? = nil, createdAt: Double? = nil, url: String? = nil, reviewState: String? = nil) {
        self.id = id
        self.author = author
        self.authorUrl = authorUrl
        self.avatarUrl = avatarUrl
        self.body = body
        self.createdAt = createdAt
        self.url = url
        self.reviewState = reviewState
    }
}

public struct PullRequestTimelineItemCommentLocation: Codable, Sendable, Equatable {
    public var path: String
    public var line: Double?
    public var startLine: Double?
    public var threadId: String?
    public var isResolved: Bool?
    public var isOutdated: Bool?

    public init(path: String, line: Double? = nil, startLine: Double? = nil, threadId: String? = nil, isResolved: Bool? = nil, isOutdated: Bool? = nil) {
        self.path = path
        self.line = line
        self.startLine = startLine
        self.threadId = threadId
        self.isResolved = isResolved
        self.isOutdated = isOutdated
    }
}

public struct PullRequestTimelineItemComment: Codable, Sendable, Equatable {
    public var id: String?
    public var kind: String = "comment"
    public var author: String?
    public var authorUrl: String?
    public var avatarUrl: String?
    public var body: String?
    public var createdAt: Double?
    public var url: String?
    public var reviewId: String?
    public var threadId: String?
    public var threadIsResolved: Bool?
    public var location: PullRequestTimelineItemCommentLocation?

    public init(id: String? = nil, author: String? = nil, authorUrl: String? = nil, avatarUrl: String? = nil, body: String? = nil, createdAt: Double? = nil, url: String? = nil, reviewId: String? = nil, threadId: String? = nil, threadIsResolved: Bool? = nil, location: PullRequestTimelineItemCommentLocation? = nil) {
        self.id = id
        self.author = author
        self.authorUrl = authorUrl
        self.avatarUrl = avatarUrl
        self.body = body
        self.createdAt = createdAt
        self.url = url
        self.reviewId = reviewId
        self.threadId = threadId
        self.threadIsResolved = threadIsResolved
        self.location = location
    }
}

public enum PullRequestTimelineItem: Codable, Sendable, Equatable {
    case review(PullRequestTimelineItemReview)
    case comment(PullRequestTimelineItemComment)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "review":
            if let v = try? PullRequestTimelineItemReview(from: decoder) { self = .review(v) } else { self = .unrecognized(raw) }
        case "comment":
            if let v = try? PullRequestTimelineItemComment(from: decoder) { self = .comment(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .review(let v): try v.encode(to: encoder)
        case .comment(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PullRequestTimelineRequest: Codable, Sendable, Equatable {
    public var type: String = "pull_request_timeline_request"
    public var cwd: String
    public var prNumber: Double
    public var repoOwner: String
    public var repoName: String
    public var requestId: String

    public init(cwd: String, prNumber: Double, repoOwner: String, repoName: String, requestId: String) {
        self.cwd = cwd
        self.prNumber = prNumber
        self.repoOwner = repoOwner
        self.repoName = repoName
        self.requestId = requestId
    }
}

public struct PullRequestTimelineResponsePayloadErrorNotFound: Codable, Sendable, Equatable {
    public var kind: String = "not_found"
    public var message: String?

    public init(message: String? = nil) {
        self.message = message
    }
}

public struct PullRequestTimelineResponsePayloadErrorForbidden: Codable, Sendable, Equatable {
    public var kind: String = "forbidden"
    public var message: String?

    public init(message: String? = nil) {
        self.message = message
    }
}

public struct PullRequestTimelineResponsePayloadErrorUnknown: Codable, Sendable, Equatable {
    public var kind: String = "unknown"
    public var message: String?

    public init(message: String? = nil) {
        self.message = message
    }
}

public enum PullRequestTimelineResponsePayloadError: Codable, Sendable, Equatable {
    case notFound(PullRequestTimelineResponsePayloadErrorNotFound)
    case forbidden(PullRequestTimelineResponsePayloadErrorForbidden)
    case unknown(PullRequestTimelineResponsePayloadErrorUnknown)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "not_found":
            if let v = try? PullRequestTimelineResponsePayloadErrorNotFound(from: decoder) { self = .notFound(v) } else { self = .unrecognized(raw) }
        case "forbidden":
            if let v = try? PullRequestTimelineResponsePayloadErrorForbidden(from: decoder) { self = .forbidden(v) } else { self = .unrecognized(raw) }
        case "unknown":
            if let v = try? PullRequestTimelineResponsePayloadErrorUnknown(from: decoder) { self = .unknown(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .notFound(let v): try v.encode(to: encoder)
        case .forbidden(let v): try v.encode(to: encoder)
        case .unknown(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct PullRequestTimelineResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String?
    public var prNumber: Double?
    public var items: [PullRequestTimelineItem]?
    public var truncated: Bool?
    public var error: PullRequestTimelineResponsePayloadError?
    public var requestId: String?
    public var githubFeaturesEnabled: Bool?
    public var authState: JSONValue?

    public init(cwd: String? = nil, prNumber: Double? = nil, items: [PullRequestTimelineItem]? = nil, truncated: Bool? = nil, error: PullRequestTimelineResponsePayloadError? = nil, requestId: String? = nil, githubFeaturesEnabled: Bool? = nil, authState: JSONValue? = nil) {
        self.cwd = cwd
        self.prNumber = prNumber
        self.items = items
        self.truncated = truncated
        self.error = error
        self.requestId = requestId
        self.githubFeaturesEnabled = githubFeaturesEnabled
        self.authState = authState
    }
}

public struct PullRequestTimelineResponse: Codable, Sendable, Equatable {
    public var type: String = "pull_request_timeline_response"
    public var payload: PullRequestTimelineResponsePayload?

    public init(payload: PullRequestTimelineResponsePayload? = nil) {
        self.payload = payload
    }
}

public struct PushUnregisterRequest: Codable, Sendable, Equatable {
    public var type: String = "push.unregister.request"
    public var token: String
    public var requestId: String

    public init(token: String, requestId: String) {
        self.token = token
        self.requestId = requestId
    }
}

public struct PushUnregisterResponse: Codable, Sendable, Equatable {
    public var type: String = "push.unregister.response"
    public var payload: PluginRemoveResponsePayload

    public init(payload: PluginRemoveResponsePayload) {
        self.payload = payload
    }
}

public struct ReadProjectConfigRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "read_project_config_request"
    public var requestId: String
    public var repoRoot: String

    public init(requestId: String, repoRoot: String) {
        self.requestId = requestId
        self.repoRoot = repoRoot
    }
}

public struct ReadProjectConfigResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "read_project_config_response"
    public var payload: JSONValue

    public init(payload: JSONValue) {
        self.payload = payload
    }
}

public struct RefreshProvidersSnapshotRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "refresh_providers_snapshot_request"
    public var cwd: String?
    public var providers: [String]?
    public var requestId: String

    public init(cwd: String? = nil, providers: [String]? = nil, requestId: String) {
        self.cwd = cwd
        self.providers = providers
        self.requestId = requestId
    }
}

public struct RefreshProvidersSnapshotResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var acknowledged: Bool

    public init(requestId: String, acknowledged: Bool) {
        self.requestId = requestId
        self.acknowledged = acknowledged
    }
}

public struct RefreshProvidersSnapshotResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "refresh_providers_snapshot_response"
    public var payload: RefreshProvidersSnapshotResponseMessagePayload

    public init(payload: RefreshProvidersSnapshotResponseMessagePayload) {
        self.payload = payload
    }
}

public struct RegisterPushTokenMessage: Codable, Sendable, Equatable {
    public var type: String = "register_push_token"
    public var token: String
    public var preferences: NotificationPreferences?

    public init(token: String, preferences: NotificationPreferences? = nil) {
        self.token = token
        self.preferences = preferences
    }
}

public struct RenameTerminalRequest: Codable, Sendable, Equatable {
    public var type: String = "terminal.rename.request"
    public var terminalId: String
    public var title: String
    public var requestId: String

    public init(terminalId: String, title: String, requestId: String) {
        self.terminalId = terminalId
        self.title = title
        self.requestId = requestId
    }
}

public struct RenameTerminalResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var success: Bool
    public var error: String?

    public init(requestId: String, success: Bool, error: String? = nil) {
        self.requestId = requestId
        self.success = success
        self.error = error
    }
}

public struct RenameTerminalResponse: Codable, Sendable, Equatable {
    public var type: String = "terminal.rename.response"
    public var payload: RenameTerminalResponsePayload

    public init(payload: RenameTerminalResponsePayload) {
        self.payload = payload
    }
}

public struct RestartServerRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "restart_server_request"
    public var reason: String?
    public var requestId: String
    public var killTerminals: Bool?

    public init(reason: String? = nil, requestId: String, killTerminals: Bool? = nil) {
        self.reason = reason
        self.requestId = requestId
        self.killTerminals = killTerminals
    }
}

public struct ResumeAgentRequestMessageOverrides: Codable, Sendable, Equatable {
    public var provider: String?
    public var cwd: String?
    public var modeId: String?
    public var model: String?
    public var thinkingOptionId: String?
    public var featureValues: [String: JSONValue]?
    public var title: String?
    public var providerOptions: [String: JSONValue]?
    public var toolPolicy: CreateAgentRequestMessageConfigToolPolicy?
    public var systemPrompt: String?
    public var mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]?

    public init(provider: String? = nil, cwd: String? = nil, modeId: String? = nil, model: String? = nil, thinkingOptionId: String? = nil, featureValues: [String: JSONValue]? = nil, title: String? = nil, providerOptions: [String: JSONValue]? = nil, toolPolicy: CreateAgentRequestMessageConfigToolPolicy? = nil, systemPrompt: String? = nil, mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]? = nil) {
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

public struct ResumeAgentRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "resume_agent_request"
    public var handle: AgentSnapshotPersistence?
    public var overrides: ResumeAgentRequestMessageOverrides?
    public var requestId: String

    public init(handle: AgentSnapshotPersistence? = nil, overrides: ResumeAgentRequestMessageOverrides? = nil, requestId: String) {
        self.handle = handle
        self.overrides = overrides
        self.requestId = requestId
    }
}

public struct ScriptStatusUpdateMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var workspaceId: String
    public var scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]

    public init(subscriptionId: String? = nil, workspaceId: String, scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]) {
        self.subscriptionId = subscriptionId
        self.workspaceId = workspaceId
        self.scripts = scripts
    }
}

public struct ScriptStatusUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "script_status_update"
    public var payload: ScriptStatusUpdateMessagePayload

    public init(payload: ScriptStatusUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct SendAgentMessage: Codable, Sendable, Equatable {
    public var type: String = "send_agent_message"
    public var agentId: String
    public var text: String
    public var messageId: String?
    public var activeTurnBehavior: String?
    public var images: [CreateAgentRequestMessageImage]?
    public var attachments: JSONValue?

    public init(agentId: String, text: String, messageId: String? = nil, activeTurnBehavior: String? = nil, images: [CreateAgentRequestMessageImage]? = nil, attachments: JSONValue? = nil) {
        self.agentId = agentId
        self.text = text
        self.messageId = messageId
        self.activeTurnBehavior = activeTurnBehavior
        self.images = images
        self.attachments = attachments
    }
}

public struct ServerCapabilitiesVoiceDictation: Codable, Sendable, Equatable {
    public var enabled: Bool
    public var reason: String

    public init(enabled: Bool, reason: String) {
        self.enabled = enabled
        self.reason = reason
    }
}

public struct ServerCapabilitiesVoice: Codable, Sendable, Equatable {
    public var dictation: ServerCapabilitiesVoiceDictation
    public var voice: ServerCapabilitiesVoiceDictation

    public init(dictation: ServerCapabilitiesVoiceDictation, voice: ServerCapabilitiesVoiceDictation) {
        self.dictation = dictation
        self.voice = voice
    }
}

public struct ServerCapabilities: Codable, Sendable, Equatable {
    public var voice: ServerCapabilitiesVoice?

    public init(voice: ServerCapabilitiesVoice? = nil) {
        self.voice = voice
    }
}

public struct SessionEventsSetSubscriptionResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?

    public init(requestId: String, subscriptionId: String? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
    }
}

public struct SessionEventsSetSubscriptionResponse: Codable, Sendable, Equatable {
    public var type: String = "session.events.set_subscription.response"
    public var payload: SessionEventsSetSubscriptionResponsePayload

    public init(payload: SessionEventsSetSubscriptionResponsePayload) {
        self.payload = payload
    }
}

public struct SetAgentModeResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_mode_response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetAgentModelResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_model_response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetAgentThinkingResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_agent_thinking_response"
    public var payload: UpdateAgentResponseMessagePayload

    public init(payload: UpdateAgentResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetAgentTimelineSubscriptionResponseMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var agentIds: [String]
    public var requestId: String
    public var timelines: [String: String]?
    public var agents: [String: AgentSnapshot]?

    public init(subscriptionId: String? = nil, agentIds: [String], requestId: String, timelines: [String: String]? = nil, agents: [String: AgentSnapshot]? = nil) {
        self.subscriptionId = subscriptionId
        self.agentIds = agentIds
        self.requestId = requestId
        self.timelines = timelines
        self.agents = agents
    }
}

public struct SetAgentTimelineSubscriptionResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "agent.timeline.set_subscription.response"
    public var payload: SetAgentTimelineSubscriptionResponseMessagePayload

    public init(payload: SetAgentTimelineSubscriptionResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetDaemonConfigRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "set_daemon_config_request"
    public var requestId: String
    public var config: MutableDaemonConfigPatch

    public init(requestId: String, config: MutableDaemonConfigPatch) {
        self.requestId = requestId
        self.config = config
    }
}

public struct SetDaemonConfigResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_daemon_config_response"
    public var payload: GetDaemonConfigResponseMessagePayload

    public init(payload: GetDaemonConfigResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SetVoiceModeMessage: Codable, Sendable, Equatable {
    public var type: String = "set_voice_mode"
    public var enabled: Bool
    public var agentId: String?
    public var requestId: String?

    public init(enabled: Bool, agentId: String? = nil, requestId: String? = nil) {
        self.enabled = enabled
        self.agentId = agentId
        self.requestId = requestId
    }
}

public struct SetVoiceModeResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var enabled: Bool
    public var agentId: String?
    public var accepted: Bool
    public var error: String?
    public var reasonCode: String?
    public var retryable: Bool?
    public var missingModelIds: [String]?

    public init(requestId: String, enabled: Bool, agentId: String? = nil, accepted: Bool, error: String? = nil, reasonCode: String? = nil, retryable: Bool? = nil, missingModelIds: [String]? = nil) {
        self.requestId = requestId
        self.enabled = enabled
        self.agentId = agentId
        self.accepted = accepted
        self.error = error
        self.reasonCode = reasonCode
        self.retryable = retryable
        self.missingModelIds = missingModelIds
    }
}

public struct SetVoiceModeResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "set_voice_mode_response"
    public var payload: SetVoiceModeResponseMessagePayload

    public init(payload: SetVoiceModeResponseMessagePayload) {
        self.payload = payload
    }
}

public struct ShutdownServerRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "shutdown_server_request"
    public var requestId: String
    public var keepTerminals: Bool?

    public init(requestId: String, keepTerminals: Bool? = nil) {
        self.requestId = requestId
        self.keepTerminals = keepTerminals
    }
}

public struct StartWorkspaceScriptRequest: Codable, Sendable, Equatable {
    public var type: String = "start_workspace_script_request"
    public var workspaceId: String
    public var scriptName: String
    public var requestId: String

    public init(workspaceId: String, scriptName: String, requestId: String) {
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.requestId = requestId
    }
}

public struct StartWorkspaceScriptResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var scriptName: String
    public var terminalId: String?
    public var error: String?

    public init(requestId: String, workspaceId: String, scriptName: String, terminalId: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.terminalId = terminalId
        self.error = error
    }
}

public struct StartWorkspaceScriptResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "start_workspace_script_response"
    public var payload: StartWorkspaceScriptResponseMessagePayload

    public init(payload: StartWorkspaceScriptResponseMessagePayload) {
        self.payload = payload
    }
}

public struct StashListRequest: Codable, Sendable, Equatable {
    public var type: String = "stash_list_request"
    public var cwd: String
    public var paseoOnly: Bool?
    public var requestId: String

    public init(cwd: String, paseoOnly: Bool? = nil, requestId: String) {
        self.cwd = cwd
        self.paseoOnly = paseoOnly
        self.requestId = requestId
    }
}

public struct StashListResponsePayloadEntry: Codable, Sendable, Equatable {
    public var index: Int
    public var message: String
    public var branch: String?
    public var isPaseo: Bool

    public init(index: Int, message: String, branch: String? = nil, isPaseo: Bool) {
        self.index = index
        self.message = message
        self.branch = branch
        self.isPaseo = isPaseo
    }
}

public struct StashListResponsePayload: Codable, Sendable, Equatable {
    public var cwd: String
    public var entries: [StashListResponsePayloadEntry]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var requestId: String

    public init(cwd: String, entries: [StashListResponsePayloadEntry], error: CheckoutDiffGetResponsePayloadError? = nil, requestId: String) {
        self.cwd = cwd
        self.entries = entries
        self.error = error
        self.requestId = requestId
    }
}

public struct StashListResponse: Codable, Sendable, Equatable {
    public var type: String = "stash_list_response"
    public var payload: StashListResponsePayload

    public init(payload: StashListResponsePayload) {
        self.payload = payload
    }
}

public struct StashPopRequest: Codable, Sendable, Equatable {
    public var type: String = "stash_pop_request"
    public var cwd: String
    public var stashIndex: Int
    public var requestId: String

    public init(cwd: String, stashIndex: Int, requestId: String) {
        self.cwd = cwd
        self.stashIndex = stashIndex
        self.requestId = requestId
    }
}

public struct StashPopResponse: Codable, Sendable, Equatable {
    public var type: String = "stash_pop_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct StashSaveRequest: Codable, Sendable, Equatable {
    public var type: String = "stash_save_request"
    public var cwd: String
    public var branch: String?
    public var requestId: String

    public init(cwd: String, branch: String? = nil, requestId: String) {
        self.cwd = cwd
        self.branch = branch
        self.requestId = requestId
    }
}

public struct StashSaveResponse: Codable, Sendable, Equatable {
    public var type: String = "stash_save_response"
    public var payload: CheckoutCommitResponsePayload

    public init(payload: CheckoutCommitResponsePayload) {
        self.payload = payload
    }
}

public struct StatusMessagePayload: Codable, Sendable, Equatable {
    public var status: String

    public init(status: String) {
        self.status = status
    }
}

public struct StatusMessage: Codable, Sendable, Equatable {
    public var type: String = "status"
    public var payload: StatusMessagePayload

    public init(payload: StatusMessagePayload) {
        self.payload = payload
    }
}

public struct SubscribeCheckoutDiffRequest: Codable, Sendable, Equatable {
    public var type: String = "subscribe_checkout_diff_request"
    public var subscriptionId: String?
    public var cwd: String
    public var compare: CheckoutDiffGetRequestCompare
    public var requestId: String

    public init(subscriptionId: String? = nil, cwd: String, compare: CheckoutDiffGetRequestCompare, requestId: String) {
        self.subscriptionId = subscriptionId
        self.cwd = cwd
        self.compare = compare
        self.requestId = requestId
    }
}

public struct SubscribeCheckoutDiffResponsePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var cwd: String
    public var files: [CheckoutDiffGetResponsePayloadFile]
    public var error: CheckoutDiffGetResponsePayloadError?
    public var diffTooLarge: Bool?
    public var requestId: String

    public init(subscriptionId: String, cwd: String, files: [CheckoutDiffGetResponsePayloadFile], error: CheckoutDiffGetResponsePayloadError? = nil, diffTooLarge: Bool? = nil, requestId: String) {
        self.subscriptionId = subscriptionId
        self.cwd = cwd
        self.files = files
        self.error = error
        self.diffTooLarge = diffTooLarge
        self.requestId = requestId
    }
}

public struct SubscribeCheckoutDiffResponse: Codable, Sendable, Equatable {
    public var type: String = "subscribe_checkout_diff_response"
    public var payload: SubscribeCheckoutDiffResponsePayload

    public init(payload: SubscribeCheckoutDiffResponsePayload) {
        self.payload = payload
    }
}

public struct SubscribeTerminalsRequest: Codable, Sendable, Equatable {
    public var type: String = "subscribe_terminals_request"
    public var requestId: String?
    public var cwd: String?
    public var workspaceId: String?

    public init(requestId: String? = nil, cwd: String? = nil, workspaceId: String? = nil) {
        self.requestId = requestId
        self.cwd = cwd
        self.workspaceId = workspaceId
    }
}

public struct SubscriptionReleaseRequest: Codable, Sendable, Equatable {
    public var type: String = "subscription.release.request"
    public var requestId: String
    public var subscriptionId: String

    public init(requestId: String, subscriptionId: String) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
    }
}

public struct SubscriptionReleaseResponse: Codable, Sendable, Equatable {
    public var type: String = "subscription.release.response"
    public var payload: BrowserHostRegisterResponsePayload

    public init(payload: BrowserHostRegisterResponsePayload) {
        self.payload = payload
    }
}

public struct TerminalAttentionRequiredPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var serverId: String?
    public var terminalId: String
    public var cwd: String
    public var workspaceId: String?
    public var reason: String
    public var title: String
    public var body: String
    public var shouldNotify: Bool

    public init(subscriptionId: String? = nil, serverId: String? = nil, terminalId: String, cwd: String, workspaceId: String? = nil, reason: String, title: String, body: String, shouldNotify: Bool) {
        self.subscriptionId = subscriptionId
        self.serverId = serverId
        self.terminalId = terminalId
        self.cwd = cwd
        self.workspaceId = workspaceId
        self.reason = reason
        self.title = title
        self.body = body
        self.shouldNotify = shouldNotify
    }
}

public struct TerminalAttentionRequired: Codable, Sendable, Equatable {
    public var type: String = "terminal_attention_required"
    public var payload: TerminalAttentionRequiredPayload

    public init(payload: TerminalAttentionRequiredPayload) {
        self.payload = payload
    }
}

public struct TerminalCell: Codable, Sendable, Equatable {
    public var char: String
    public var fg: Double?
    public var bg: Double?
    public var fgMode: Double?
    public var bgMode: Double?
    public var bold: Bool?
    public var italic: Bool?
    public var underline: Bool?
    public var dim: Bool?
    public var inverse: Bool?
    public var strikethrough: Bool?

    public init(char: String, fg: Double? = nil, bg: Double? = nil, fgMode: Double? = nil, bgMode: Double? = nil, bold: Bool? = nil, italic: Bool? = nil, underline: Bool? = nil, dim: Bool? = nil, inverse: Bool? = nil, strikethrough: Bool? = nil) {
        self.char = char
        self.fg = fg
        self.bg = bg
        self.fgMode = fgMode
        self.bgMode = bgMode
        self.bold = bold
        self.italic = italic
        self.underline = underline
        self.dim = dim
        self.inverse = inverse
        self.strikethrough = strikethrough
    }
}

public struct TerminalCursor: Codable, Sendable, Equatable {
    public var row: Double
    public var col: Double
    public var hidden: Bool?
    public var style: String?
    public var blink: Bool?

    public init(row: Double, col: Double, hidden: Bool? = nil, style: String? = nil, blink: Bool? = nil) {
        self.row = row
        self.col = col
        self.hidden = hidden
        self.style = style
        self.blink = blink
    }
}

public struct TerminalState: Codable, Sendable, Equatable {
    public var rows: Double
    public var cols: Double
    public var grid: [[TerminalCell]]
    public var scrollback: [[TerminalCell]]
    public var cursor: TerminalCursor
    public var title: String?
    public var gridWrapped: [Bool]?
    public var scrollbackWrapped: [Bool]?

    public init(rows: Double, cols: Double, grid: [[TerminalCell]], scrollback: [[TerminalCell]], cursor: TerminalCursor, title: String? = nil, gridWrapped: [Bool]? = nil, scrollbackWrapped: [Bool]? = nil) {
        self.rows = rows
        self.cols = cols
        self.grid = grid
        self.scrollback = scrollback
        self.cursor = cursor
        self.title = title
        self.gridWrapped = gridWrapped
        self.scrollbackWrapped = scrollbackWrapped
    }
}

public struct TerminalStreamExitPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var terminalId: String
    public var error: String?

    public init(subscriptionId: String? = nil, terminalId: String, error: String? = nil) {
        self.subscriptionId = subscriptionId
        self.terminalId = terminalId
        self.error = error
    }
}

public struct TerminalStreamExit: Codable, Sendable, Equatable {
    public var type: String = "terminal_stream_exit"
    public var payload: TerminalStreamExitPayload

    public init(payload: TerminalStreamExitPayload) {
        self.payload = payload
    }
}

public struct TerminalsChangedPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var requestId: String?
    public var workspaceId: String?
    public var cwd: String?
    public var terminals: [ListTerminalsResponsePayloadTerminal]

    public init(subscriptionId: String? = nil, requestId: String? = nil, workspaceId: String? = nil, cwd: String? = nil, terminals: [ListTerminalsResponsePayloadTerminal]) {
        self.subscriptionId = subscriptionId
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.cwd = cwd
        self.terminals = terminals
    }
}

public struct TerminalsChanged: Codable, Sendable, Equatable {
    public var type: String = "terminals_changed"
    public var payload: TerminalsChangedPayload

    public init(payload: TerminalsChangedPayload) {
        self.payload = payload
    }
}

public struct TranscriptionResultMessagePayload: Codable, Sendable, Equatable {
    public var text: String
    public var language: String?
    public var duration: Double?
    public var requestId: String
    public var avgLogprob: Double?
    public var isLowConfidence: Bool?
    public var byteLength: Double?
    public var format: String?
    public var debugRecordingPath: String?

    public init(text: String, language: String? = nil, duration: Double? = nil, requestId: String, avgLogprob: Double? = nil, isLowConfidence: Bool? = nil, byteLength: Double? = nil, format: String? = nil, debugRecordingPath: String? = nil) {
        self.text = text
        self.language = language
        self.duration = duration
        self.requestId = requestId
        self.avgLogprob = avgLogprob
        self.isLowConfidence = isLowConfidence
        self.byteLength = byteLength
        self.format = format
        self.debugRecordingPath = debugRecordingPath
    }
}

public struct TranscriptionResultMessage: Codable, Sendable, Equatable {
    public var type: String = "transcription_result"
    public var payload: TranscriptionResultMessagePayload

    public init(payload: TranscriptionResultMessagePayload) {
        self.payload = payload
    }
}

public struct TunnelExposureChangedPayloadExposureTarget: Codable, Sendable, Equatable {
    public var host: String
    public var port: Int
    public var label: String?
    public var slug: String?

    public init(host: String, port: Int, label: String? = nil, slug: String? = nil) {
        self.host = host
        self.port = port
        self.label = label
        self.slug = slug
    }
}

public struct TunnelExposureChangedPayloadExposure: Codable, Sendable, Equatable {
    public var id: String
    public var providerId: String
    public var target: TunnelExposureChangedPayloadExposureTarget
    public var state: String
    public var url: String?
    public var stability: String?
    public var detail: String?
    public var error: String?
    public var createdAt: String
    public var updatedAt: String

    public init(id: String, providerId: String, target: TunnelExposureChangedPayloadExposureTarget, state: String, url: String? = nil, stability: String? = nil, detail: String? = nil, error: String? = nil, createdAt: String, updatedAt: String) {
        self.id = id
        self.providerId = providerId
        self.target = target
        self.state = state
        self.url = url
        self.stability = stability
        self.detail = detail
        self.error = error
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct TunnelExposureChangedPayload: Codable, Sendable, Equatable {
    public var subscriptionId: String
    public var exposure: TunnelExposureChangedPayloadExposure

    public init(subscriptionId: String, exposure: TunnelExposureChangedPayloadExposure) {
        self.subscriptionId = subscriptionId
        self.exposure = exposure
    }
}

public struct TunnelExposureChanged: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposure.changed"
    public var payload: TunnelExposureChangedPayload

    public init(payload: TunnelExposureChangedPayload) {
        self.payload = payload
    }
}

public struct TunnelExposureCloseRequest: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposure.close.request"
    public var requestId: String
    public var exposureId: String

    public init(requestId: String, exposureId: String) {
        self.requestId = requestId
        self.exposureId = exposureId
    }
}

public struct TunnelExposureCloseResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var exposureId: String
    public var closed: Bool

    public init(requestId: String, exposureId: String, closed: Bool) {
        self.requestId = requestId
        self.exposureId = exposureId
        self.closed = closed
    }
}

public struct TunnelExposureCloseResponse: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposure.close.response"
    public var payload: TunnelExposureCloseResponsePayload

    public init(payload: TunnelExposureCloseResponsePayload) {
        self.payload = payload
    }
}

public struct TunnelExposureOpenRequest: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposure.open.request"
    public var requestId: String
    public var providerId: String
    public var host: String
    public var port: Int
    public var id: String?
    public var label: String?
    public var slug: String?

    public init(requestId: String, providerId: String, host: String, port: Int, id: String? = nil, label: String? = nil, slug: String? = nil) {
        self.requestId = requestId
        self.providerId = providerId
        self.host = host
        self.port = port
        self.id = id
        self.label = label
        self.slug = slug
    }
}

public struct TunnelExposureOpenResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var exposure: TunnelExposureChangedPayloadExposure

    public init(requestId: String, exposure: TunnelExposureChangedPayloadExposure) {
        self.requestId = requestId
        self.exposure = exposure
    }
}

public struct TunnelExposureOpenResponse: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposure.open.response"
    public var payload: TunnelExposureOpenResponsePayload

    public init(payload: TunnelExposureOpenResponsePayload) {
        self.payload = payload
    }
}

public struct TunnelExposuresListRequest: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposures.list.request"
    public var requestId: String
    public var observe: Bool?

    public init(requestId: String, observe: Bool? = nil) {
        self.requestId = requestId
        self.observe = observe
    }
}

public struct TunnelExposuresListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var exposures: [TunnelExposureChangedPayloadExposure]
    public var subscriptionId: String?

    public init(requestId: String, exposures: [TunnelExposureChangedPayloadExposure], subscriptionId: String? = nil) {
        self.requestId = requestId
        self.exposures = exposures
        self.subscriptionId = subscriptionId
    }
}

public struct TunnelExposuresListResponse: Codable, Sendable, Equatable {
    public var type: String = "tunnel.exposures.list.response"
    public var payload: TunnelExposuresListResponsePayload

    public init(payload: TunnelExposuresListResponsePayload) {
        self.payload = payload
    }
}

public struct TunnelProviderAvailabilityAvailable: Codable, Sendable, Equatable {
    public var status: String = "available"
    public var detail: String?

    public init(detail: String? = nil) {
        self.detail = detail
    }
}

public struct TunnelProviderAvailabilityUnavailable: Codable, Sendable, Equatable {
    public var status: String = "unavailable"
    public var reason: String
    public var installUrl: String?
    public var fixHint: String?

    public init(reason: String, installUrl: String? = nil, fixHint: String? = nil) {
        self.reason = reason
        self.installUrl = installUrl
        self.fixHint = fixHint
    }
}

public enum TunnelProviderAvailability: Codable, Sendable, Equatable {
    case available(TunnelProviderAvailabilityAvailable)
    case unavailable(TunnelProviderAvailabilityUnavailable)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "available":
            if let v = try? TunnelProviderAvailabilityAvailable(from: decoder) { self = .available(v) } else { self = .unrecognized(raw) }
        case "unavailable":
            if let v = try? TunnelProviderAvailabilityUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .available(let v): try v.encode(to: encoder)
        case .unavailable(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct TunnelProviderInfo: Codable, Sendable, Equatable {
    public var id: String
    public var pluginId: String
    public var label: String
    public var description: String?
    public var docsUrl: String?
    public var availability: TunnelProviderAvailability

    public init(id: String, pluginId: String, label: String, description: String? = nil, docsUrl: String? = nil, availability: TunnelProviderAvailability) {
        self.id = id
        self.pluginId = pluginId
        self.label = label
        self.description = description
        self.docsUrl = docsUrl
        self.availability = availability
    }
}

public struct TunnelProvidersListRequest: Codable, Sendable, Equatable {
    public var type: String = "tunnel.providers.list.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct TunnelProvidersListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var providers: [TunnelProviderInfo]

    public init(requestId: String, providers: [TunnelProviderInfo]) {
        self.requestId = requestId
        self.providers = providers
    }
}

public struct TunnelProvidersListResponse: Codable, Sendable, Equatable {
    public var type: String = "tunnel.providers.list.response"
    public var payload: TunnelProvidersListResponsePayload

    public init(payload: TunnelProvidersListResponsePayload) {
        self.payload = payload
    }
}

public struct UnsubscribeCheckoutDiffRequest: Codable, Sendable, Equatable {
    public var type: String = "unsubscribe_checkout_diff_request"
    public var subscriptionId: String

    public init(subscriptionId: String) {
        self.subscriptionId = subscriptionId
    }
}

public struct UnsubscribeTerminalsRequest: Codable, Sendable, Equatable {
    public var type: String = "unsubscribe_terminals_request"
    public var cwd: String?
    public var workspaceId: String?

    public init(cwd: String? = nil, workspaceId: String? = nil) {
        self.cwd = cwd
        self.workspaceId = workspaceId
    }
}

public struct UsageListReportsRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "usage.list_reports.request"
    public var agentId: String?
    public var requestId: String
    public var reportIds: [String]?
    public var forceRefresh: Bool?

    public init(agentId: String? = nil, requestId: String, reportIds: [String]? = nil, forceRefresh: Bool? = nil) {
        self.agentId = agentId
        self.requestId = requestId
        self.reportIds = reportIds
        self.forceRefresh = forceRefresh
    }
}

public struct UsageListReportsResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "usage.list_reports.response"
    public var payload: LegacyOpenInEditorResponseMessagePayload

    public init(payload: LegacyOpenInEditorResponseMessagePayload) {
        self.payload = payload
    }
}

public struct UsageListReportsUpdateMessagePayloadReportAccount: Codable, Sendable, Equatable {
    public var label: String?

    public init(label: String? = nil) {
        self.label = label
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportAvailable: Codable, Sendable, Equatable {
    public var status: String = "available"
    public var planLabel: String?
    public var observedAt: String?
    public var windows: [ProviderUsageListResponseMessagePayloadProviderWindow]
    public var balances: [ProviderUsageBalance]?
    public var details: [ProviderUsageDetail]?

    public init(planLabel: String? = nil, observedAt: String? = nil, windows: [ProviderUsageListResponseMessagePayloadProviderWindow], balances: [ProviderUsageBalance]? = nil, details: [ProviderUsageDetail]? = nil) {
        self.planLabel = planLabel
        self.observedAt = observedAt
        self.windows = windows
        self.balances = balances
        self.details = details
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemExpired: Codable, Sendable, Equatable {
    public var kind: String = "expired"
    public var expiresAt: String
    public var refreshedBy: String?

    public init(expiresAt: String, refreshedBy: String? = nil) {
        self.expiresAt = expiresAt
        self.refreshedBy = refreshedBy
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemRejected: Codable, Sendable, Equatable {
    public var kind: String = "rejected"
    public var status: Int
    public var refreshedBy: String?

    public init(status: Int, refreshedBy: String? = nil) {
        self.status = status
        self.refreshedBy = refreshedBy
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemNoQuota: Codable, Sendable, Equatable {
    public var kind: String = "no_quota"
    public var detail: String

    public init(detail: String) {
        self.detail = detail
    }
}

public enum UsageListReportsUpdateMessagePayloadReportReportUnavailableProblem: Codable, Sendable, Equatable {
    case expired(UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemExpired)
    case rejected(UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemRejected)
    case noQuota(UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemNoQuota)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "expired":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemExpired(from: decoder) { self = .expired(v) } else { self = .unrecognized(raw) }
        case "rejected":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemRejected(from: decoder) { self = .rejected(v) } else { self = .unrecognized(raw) }
        case "no_quota":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailableProblemNoQuota(from: decoder) { self = .noQuota(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .expired(let v): try v.encode(to: encoder)
        case .rejected(let v): try v.encode(to: encoder)
        case .noQuota(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportUnavailable: Codable, Sendable, Equatable {
    public var status: String = "unavailable"
    public var problem: UsageListReportsUpdateMessagePayloadReportReportUnavailableProblem

    public init(problem: UsageListReportsUpdateMessagePayloadReportReportUnavailableProblem) {
        self.problem = problem
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportError: Codable, Sendable, Equatable {
    public var status: String = "error"
    public var error: String
    public var retryAt: String?

    public init(error: String, retryAt: String? = nil) {
        self.error = error
        self.retryAt = retryAt
    }
}

public struct UsageListReportsUpdateMessagePayloadReportReportNotFetched: Codable, Sendable, Equatable {
    public var status: String = "not_fetched"

    public init() {
    }
}

public enum UsageListReportsUpdateMessagePayloadReportReport: Codable, Sendable, Equatable {
    case available(UsageListReportsUpdateMessagePayloadReportReportAvailable)
    case unavailable(UsageListReportsUpdateMessagePayloadReportReportUnavailable)
    case error(UsageListReportsUpdateMessagePayloadReportReportError)
    case notFetched(UsageListReportsUpdateMessagePayloadReportReportNotFetched)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "available":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportAvailable(from: decoder) { self = .available(v) } else { self = .unrecognized(raw) }
        case "unavailable":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        case "not_fetched":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportNotFetched(from: decoder) { self = .notFetched(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .available(let v): try v.encode(to: encoder)
        case .unavailable(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .notFetched(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct UsageListReportsUpdateMessagePayloadReportRefreshDeferred: Codable, Sendable, Equatable {
    public var reason: String
    public var retryAt: String

    public init(reason: String, retryAt: String) {
        self.reason = reason
        self.retryAt = retryAt
    }
}

public struct UsageListReportsUpdateMessagePayloadReportLastSuccessful: Codable, Sendable, Equatable {
    public var fetchedAt: String
    public var report: UsageListReportsUpdateMessagePayloadReportReportAvailable

    public init(fetchedAt: String, report: UsageListReportsUpdateMessagePayloadReportReportAvailable) {
        self.fetchedAt = fetchedAt
        self.report = report
    }
}

public enum UsageListReportsUpdateMessagePayloadReportLoginErrorReport: Codable, Sendable, Equatable {
    case unavailable(UsageListReportsUpdateMessagePayloadReportReportUnavailable)
    case error(UsageListReportsUpdateMessagePayloadReportReportError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "unavailable":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .unavailable(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct UsageListReportsUpdateMessagePayloadReportLoginError: Codable, Sendable, Equatable {
    public var harness: String
    public var report: UsageListReportsUpdateMessagePayloadReportLoginErrorReport

    public init(harness: String, report: UsageListReportsUpdateMessagePayloadReportLoginErrorReport) {
        self.harness = harness
        self.report = report
    }
}

public struct UsageListReportsUpdateMessagePayloadReport: Codable, Sendable, Equatable {
    public var id: String
    public var account: UsageListReportsUpdateMessagePayloadReportAccount
    public var fetchedAt: String
    public var sourceId: String
    public var sourceLabel: String
    public var icon: String?
    public var defaultEnabled: Bool?
    public var refresh: String?
    public var report: UsageListReportsUpdateMessagePayloadReportReport
    public var successfulAt: String?
    public var refreshDeferred: UsageListReportsUpdateMessagePayloadReportRefreshDeferred?
    public var lastSuccessful: UsageListReportsUpdateMessagePayloadReportLastSuccessful?
    public var loginErrors: [UsageListReportsUpdateMessagePayloadReportLoginError]?

    public init(id: String, account: UsageListReportsUpdateMessagePayloadReportAccount, fetchedAt: String, sourceId: String, sourceLabel: String, icon: String? = nil, defaultEnabled: Bool? = nil, refresh: String? = nil, report: UsageListReportsUpdateMessagePayloadReportReport, successfulAt: String? = nil, refreshDeferred: UsageListReportsUpdateMessagePayloadReportRefreshDeferred? = nil, lastSuccessful: UsageListReportsUpdateMessagePayloadReportLastSuccessful? = nil, loginErrors: [UsageListReportsUpdateMessagePayloadReportLoginError]? = nil) {
        self.id = id
        self.account = account
        self.fetchedAt = fetchedAt
        self.sourceId = sourceId
        self.sourceLabel = sourceLabel
        self.icon = icon
        self.defaultEnabled = defaultEnabled
        self.refresh = refresh
        self.report = report
        self.successfulAt = successfulAt
        self.refreshDeferred = refreshDeferred
        self.lastSuccessful = lastSuccessful
        self.loginErrors = loginErrors
    }
}

public struct UsageListReportsUpdateMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var report: UsageListReportsUpdateMessagePayloadReport

    public init(requestId: String, report: UsageListReportsUpdateMessagePayloadReport) {
        self.requestId = requestId
        self.report = report
    }
}

public struct UsageListReportsUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "usage.list_reports.update"
    public var payload: UsageListReportsUpdateMessagePayload

    public init(payload: UsageListReportsUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct UsageReportChangedStatusPayload: Codable, Sendable, Equatable {
    public var status: String = "usage_report_changed"
    public var report: UsageListReportsUpdateMessagePayloadReport

    public init(report: UsageListReportsUpdateMessagePayloadReport) {
        self.report = report
    }
}

public enum UsageReport: Codable, Sendable, Equatable {
    case available(UsageListReportsUpdateMessagePayloadReportReportAvailable)
    case unavailable(UsageListReportsUpdateMessagePayloadReportReportUnavailable)
    case error(UsageListReportsUpdateMessagePayloadReportReportError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "available":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportAvailable(from: decoder) { self = .available(v) } else { self = .unrecognized(raw) }
        case "unavailable":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? UsageListReportsUpdateMessagePayloadReportReportError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .available(let v): try v.encode(to: encoder)
        case .unavailable(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct ValidateBranchRequest: Codable, Sendable, Equatable {
    public var type: String = "validate_branch_request"
    public var cwd: String
    public var branchName: String
    public var requestId: String

    public init(cwd: String, branchName: String, requestId: String) {
        self.cwd = cwd
        self.branchName = branchName
        self.requestId = requestId
    }
}

public struct ValidateBranchResponsePayload: Codable, Sendable, Equatable {
    public var exists: Bool
    public var resolvedRef: String?
    public var isRemote: Bool
    public var error: String?
    public var requestId: String

    public init(exists: Bool, resolvedRef: String? = nil, isRemote: Bool, error: String? = nil, requestId: String) {
        self.exists = exists
        self.resolvedRef = resolvedRef
        self.isRemote = isRemote
        self.error = error
        self.requestId = requestId
    }
}

public struct ValidateBranchResponse: Codable, Sendable, Equatable {
    public var type: String = "validate_branch_response"
    public var payload: ValidateBranchResponsePayload

    public init(payload: ValidateBranchResponsePayload) {
        self.payload = payload
    }
}

public struct VoiceAudioChunkMessage: Codable, Sendable, Equatable {
    public var type: String = "voice_audio_chunk"
    public var audio: String
    public var format: String
    public var isLast: Bool

    public init(audio: String, format: String, isLast: Bool) {
        self.audio = audio
        self.format = format
        self.isLast = isLast
    }
}

public struct VoiceInputStateMessagePayload: Codable, Sendable, Equatable {
    public var isSpeaking: Bool

    public init(isSpeaking: Bool) {
        self.isSpeaking = isSpeaking
    }
}

public struct VoiceInputStateMessage: Codable, Sendable, Equatable {
    public var type: String = "voice_input_state"
    public var payload: VoiceInputStateMessagePayload

    public init(payload: VoiceInputStateMessagePayload) {
        self.payload = payload
    }
}

public struct WSPingMessage: Codable, Sendable, Equatable {
    public var type: String = "ping"

    public init() {
    }
}

public struct WSPongMessage: Codable, Sendable, Equatable {
    public var type: String = "pong"

    public init() {
    }
}

public struct WSRecordingStateMessage: Codable, Sendable, Equatable {
    public var type: String = "recording_state"
    public var isRecording: Bool

    public init(isRecording: Bool) {
        self.isRecording = isRecording
    }
}

public struct WSTunnelErrorMessage: Codable, Sendable, Equatable {
    public var type: String = "tunnel_error"
    public var code: String
    public var message: String

    public init(code: String, message: String) {
        self.code = code
        self.message = message
    }
}

public struct WSTunnelHandshakeResponseTunnelReady: Codable, Sendable, Equatable {
    public var type: String = "tunnel_ready"
    public var maxFramePayloadBytes: Int
    public var initialStreamWindowBytes: Int
    public var initialConnectionWindowBytes: Int

    public init(maxFramePayloadBytes: Int, initialStreamWindowBytes: Int, initialConnectionWindowBytes: Int) {
        self.maxFramePayloadBytes = maxFramePayloadBytes
        self.initialStreamWindowBytes = initialStreamWindowBytes
        self.initialConnectionWindowBytes = initialConnectionWindowBytes
    }
}

public enum WSTunnelHandshakeResponse: Codable, Sendable, Equatable {
    case tunnelReady(WSTunnelHandshakeResponseTunnelReady)
    case tunnelError(WSTunnelErrorMessage)
    case unrecognized(JSONValue)

    public static let discriminator = "type"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["type"]?.stringValue {
        case "tunnel_ready":
            if let v = try? WSTunnelHandshakeResponseTunnelReady(from: decoder) { self = .tunnelReady(v) } else { self = .unrecognized(raw) }
        case "tunnel_error":
            if let v = try? WSTunnelErrorMessage(from: decoder) { self = .tunnelError(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .tunnelReady(let v): try v.encode(to: encoder)
        case .tunnelError(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WSTunnelHelloMessage: Codable, Sendable, Equatable {
    public var type: String = "tunnel_hello"
    public var ticket: String

    public init(ticket: String) {
        self.ticket = ticket
    }
}

public struct WaitForFinishRequest: Codable, Sendable, Equatable {
    public var type: String = "wait_for_finish_request"
    public var requestId: String
    public var agentId: String
    public var timeoutMs: Int?

    public init(requestId: String, agentId: String, timeoutMs: Int? = nil) {
        self.requestId = requestId
        self.agentId = agentId
        self.timeoutMs = timeoutMs
    }
}

public struct WaitForFinishResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var status: String
    public var final: AgentSnapshot?
    public var error: String?
    public var lastMessage: String?

    public init(requestId: String, status: String, final: AgentSnapshot? = nil, error: String? = nil, lastMessage: String? = nil) {
        self.requestId = requestId
        self.status = status
        self.final = final
        self.error = error
        self.lastMessage = lastMessage
    }
}

public struct WaitForFinishResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "wait_for_finish_response"
    public var payload: WaitForFinishResponseMessagePayload

    public init(payload: WaitForFinishResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceArchiveInspectRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.inspect.request"
    public var workspaceIds: [String]
    public var requestId: String

    public init(workspaceIds: [String], requestId: String) {
        self.workspaceIds = workspaceIds
        self.requestId = requestId
    }
}

public struct WorkspaceArchiveInspectResponsePayloadResult: Codable, Sendable, Equatable {
    public var workspaceId: String
    public var warnings: [PaseoWorktreeArchiveResponsePayloadWarning]
    public var error: String?

    public init(workspaceId: String, warnings: [PaseoWorktreeArchiveResponsePayloadWarning], error: String? = nil) {
        self.workspaceId = workspaceId
        self.warnings = warnings
        self.error = error
    }
}

public struct WorkspaceArchiveInspectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var results: [WorkspaceArchiveInspectResponsePayloadResult]
    public var error: String?

    public init(requestId: String, results: [WorkspaceArchiveInspectResponsePayloadResult], error: String? = nil) {
        self.requestId = requestId
        self.results = results
        self.error = error
    }
}

public struct WorkspaceArchiveInspectResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.inspect.response"
    public var payload: WorkspaceArchiveInspectResponsePayload

    public init(payload: WorkspaceArchiveInspectResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceArchiveListRequestBefore: Codable, Sendable, Equatable {
    public var archivedAt: String
    public var workspaceId: String

    public init(archivedAt: String, workspaceId: String) {
        self.archivedAt = archivedAt
        self.workspaceId = workspaceId
    }
}

public struct WorkspaceArchiveListRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.list.request"
    public var requestId: String
    public var limit: Int
    public var query: String?
    public var workspaceId: String?
    public var includeBackground: Bool?
    public var before: WorkspaceArchiveListRequestBefore?

    public init(requestId: String, limit: Int, query: String? = nil, workspaceId: String? = nil, includeBackground: Bool? = nil, before: WorkspaceArchiveListRequestBefore? = nil) {
        self.requestId = requestId
        self.limit = limit
        self.query = query
        self.workspaceId = workspaceId
        self.includeBackground = includeBackground
        self.before = before
    }
}

public struct WorkspaceArchiveListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaces: [ArchivedWorkspacePayload]
    public var hasMore: Bool

    public init(requestId: String, workspaces: [ArchivedWorkspacePayload], hasMore: Bool) {
        self.requestId = requestId
        self.workspaces = workspaces
        self.hasMore = hasMore
    }
}

public struct WorkspaceArchiveListResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.list.response"
    public var payload: WorkspaceArchiveListResponsePayload

    public init(payload: WorkspaceArchiveListResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceArchiveUndoRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.undo.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceArchiveUndoResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var accepted: Bool
    public var error: String?

    public init(requestId: String, workspaceId: String, accepted: Bool, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.accepted = accepted
        self.error = error
    }
}

public struct WorkspaceArchiveUndoResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.archive.undo.response"
    public var payload: WorkspaceArchiveUndoResponsePayload

    public init(payload: WorkspaceArchiveUndoResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceBaseBranchSetRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.base_branch.set.request"
    public var workspaceId: String
    public var baseRef: String
    public var requestId: String

    public init(workspaceId: String, baseRef: String, requestId: String) {
        self.workspaceId = workspaceId
        self.baseRef = baseRef
        self.requestId = requestId
    }
}

public struct WorkspaceBaseBranchSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var accepted: Bool
    public var baseRef: String?
    public var error: String?

    public init(requestId: String, workspaceId: String, accepted: Bool, baseRef: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.accepted = accepted
        self.baseRef = baseRef
        self.error = error
    }
}

public struct WorkspaceBaseBranchSetResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.base_branch.set.response"
    public var payload: WorkspaceBaseBranchSetResponsePayload

    public init(payload: WorkspaceBaseBranchSetResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceClearAttentionRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.clear_attention.request"
    public var workspaceId: JSONValue
    public var requestId: String

    public init(workspaceId: JSONValue, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceClearAttentionResponsePayloadResult: Codable, Sendable, Equatable {
    public var workspaceId: String
    public var clearedAgentIds: [String]
    public var success: Bool
    public var error: String?

    public init(workspaceId: String, clearedAgentIds: [String], success: Bool, error: String? = nil) {
        self.workspaceId = workspaceId
        self.clearedAgentIds = clearedAgentIds
        self.success = success
        self.error = error
    }
}

public struct WorkspaceClearAttentionResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: JSONValue
    public var clearedAgentIds: [String]
    public var results: [WorkspaceClearAttentionResponsePayloadResult]
    public var success: Bool
    public var error: String?

    public init(requestId: String, workspaceId: JSONValue, clearedAgentIds: [String], results: [WorkspaceClearAttentionResponsePayloadResult], success: Bool, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.clearedAgentIds = clearedAgentIds
        self.results = results
        self.success = success
        self.error = error
    }
}

public struct WorkspaceClearAttentionResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.clear_attention.response"
    public var payload: WorkspaceClearAttentionResponsePayload

    public init(payload: WorkspaceClearAttentionResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceCreationUpdate: Codable, Sendable, Equatable {
    public var type: String = "workspace.create.update"
    public var payload: AgentCreationUpdatePayload

    public init(payload: AgentCreationUpdatePayload) {
        self.payload = payload
    }
}

public struct WorkspaceGithubSearchRepositoriesRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.github.search_repositories.request"
    public var query: String
    public var limit: Int?
    public var requestId: String

    public init(query: String, limit: Int? = nil, requestId: String) {
        self.query = query
        self.limit = limit
        self.requestId = requestId
    }
}

public struct WorkspaceGithubSearchRepositoriesResponsePayloadSuccess: Codable, Sendable, Equatable {
    public var status: String = "success"
    public var requestId: String
    public var repositories: [GithubRepository]
    public var available: Bool
    public var error: JSONValue

    public init(requestId: String, repositories: [GithubRepository], available: Bool, error: JSONValue) {
        self.requestId = requestId
        self.repositories = repositories
        self.available = available
        self.error = error
    }
}

public struct WorkspaceGithubSearchRepositoriesResponsePayloadUnavailable: Codable, Sendable, Equatable {
    public var status: String = "unavailable"
    public var requestId: String
    public var repositories: [GithubRepository]
    public var reason: String = "gh_missing"
    public var available: Bool
    public var error: String

    public init(requestId: String, repositories: [GithubRepository], available: Bool, error: String) {
        self.requestId = requestId
        self.repositories = repositories
        self.available = available
        self.error = error
    }
}

public struct WorkspaceGithubSearchRepositoriesResponsePayloadUnauthenticated: Codable, Sendable, Equatable {
    public var status: String = "unauthenticated"
    public var requestId: String
    public var repositories: [GithubRepository]
    public var available: Bool
    public var error: String

    public init(requestId: String, repositories: [GithubRepository], available: Bool, error: String) {
        self.requestId = requestId
        self.repositories = repositories
        self.available = available
        self.error = error
    }
}

public struct WorkspaceGithubSearchRepositoriesResponsePayloadError: Codable, Sendable, Equatable {
    public var status: String = "error"
    public var requestId: String
    public var repositories: [GithubRepository]
    public var available: Bool
    public var error: String

    public init(requestId: String, repositories: [GithubRepository], available: Bool, error: String) {
        self.requestId = requestId
        self.repositories = repositories
        self.available = available
        self.error = error
    }
}

public enum WorkspaceGithubSearchRepositoriesResponsePayload: Codable, Sendable, Equatable {
    case success(WorkspaceGithubSearchRepositoriesResponsePayloadSuccess)
    case unavailable(WorkspaceGithubSearchRepositoriesResponsePayloadUnavailable)
    case unauthenticated(WorkspaceGithubSearchRepositoriesResponsePayloadUnauthenticated)
    case error(WorkspaceGithubSearchRepositoriesResponsePayloadError)
    case unrecognized(JSONValue)

    public static let discriminator = "status"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["status"]?.stringValue {
        case "success":
            if let v = try? WorkspaceGithubSearchRepositoriesResponsePayloadSuccess(from: decoder) { self = .success(v) } else { self = .unrecognized(raw) }
        case "unavailable":
            if let v = try? WorkspaceGithubSearchRepositoriesResponsePayloadUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        case "unauthenticated":
            if let v = try? WorkspaceGithubSearchRepositoriesResponsePayloadUnauthenticated(from: decoder) { self = .unauthenticated(v) } else { self = .unrecognized(raw) }
        case "error":
            if let v = try? WorkspaceGithubSearchRepositoriesResponsePayloadError(from: decoder) { self = .error(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .success(let v): try v.encode(to: encoder)
        case .unavailable(let v): try v.encode(to: encoder)
        case .unauthenticated(let v): try v.encode(to: encoder)
        case .error(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WorkspaceGithubSearchRepositoriesResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.github.search_repositories.response"
    public var payload: WorkspaceGithubSearchRepositoriesResponsePayload

    public init(payload: WorkspaceGithubSearchRepositoriesResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelAssignmentSetRequestLabel: Codable, Sendable, Equatable {
    public var name: String
    public var color: String

    public init(name: String, color: String) {
        self.name = name
        self.color = color
    }
}

public struct WorkspaceLabelAssignmentSetRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.assignment.set.request"
    public var requestId: String
    public var workspaceId: String
    public var label: WorkspaceLabelAssignmentSetRequestLabel
    public var assigned: Bool

    public init(requestId: String, workspaceId: String, label: WorkspaceLabelAssignmentSetRequestLabel, assigned: Bool) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.label = label
        self.assigned = assigned
    }
}

public struct WorkspaceLabelAssignmentSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var label: WorkspaceLabelAssignmentSetRequestLabel
    public var workspaceLabels: [String]

    public init(requestId: String, label: WorkspaceLabelAssignmentSetRequestLabel, workspaceLabels: [String]) {
        self.requestId = requestId
        self.label = label
        self.workspaceLabels = workspaceLabels
    }
}

public struct WorkspaceLabelAssignmentSetResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.assignment.set.response"
    public var payload: WorkspaceLabelAssignmentSetResponsePayload

    public init(payload: WorkspaceLabelAssignmentSetResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelDeleteInspectRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.delete.inspect.request"
    public var requestId: String
    public var name: String

    public init(requestId: String, name: String) {
        self.requestId = requestId
        self.name = name
    }
}

public struct WorkspaceLabelDeleteInspectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var affectedWorkspaceCount: Int

    public init(requestId: String, affectedWorkspaceCount: Int) {
        self.requestId = requestId
        self.affectedWorkspaceCount = affectedWorkspaceCount
    }
}

public struct WorkspaceLabelDeleteInspectResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.delete.inspect.response"
    public var payload: WorkspaceLabelDeleteInspectResponsePayload

    public init(payload: WorkspaceLabelDeleteInspectResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelDeleteRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.delete.request"
    public var requestId: String
    public var name: String

    public init(requestId: String, name: String) {
        self.requestId = requestId
        self.name = name
    }
}

public struct WorkspaceLabelDeleteResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.delete.response"
    public var payload: WorkspaceLabelDeleteInspectResponsePayload

    public init(payload: WorkspaceLabelDeleteInspectResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelListRequestSync: Codable, Sendable, Equatable {
    public var generation: String
    public var afterSeq: Int

    public init(generation: String, afterSeq: Int) {
        self.generation = generation
        self.afterSeq = afterSeq
    }
}

public struct WorkspaceLabelListRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.list.request"
    public var requestId: String
    public var subscribe: FetchAgentsRequestMessageSubscribe?
    public var sync: WorkspaceLabelListRequestSync?

    public init(requestId: String, subscribe: FetchAgentsRequestMessageSubscribe? = nil, sync: WorkspaceLabelListRequestSync? = nil) {
        self.requestId = requestId
        self.subscribe = subscribe
        self.sync = sync
    }
}

public struct WorkspaceLabelListResponsePayloadSyncRemoval: Codable, Sendable, Equatable {
    public var name: String
    public var seq: Int

    public init(name: String, seq: Int) {
        self.name = name
        self.seq = seq
    }
}

public struct WorkspaceLabelListResponsePayloadSync: Codable, Sendable, Equatable {
    public var mode: String
    public var generation: String
    public var headSeq: Int
    public var removals: [WorkspaceLabelListResponsePayloadSyncRemoval]

    public init(mode: String, generation: String, headSeq: Int, removals: [WorkspaceLabelListResponsePayloadSyncRemoval]) {
        self.mode = mode
        self.generation = generation
        self.headSeq = headSeq
        self.removals = removals
    }
}

public struct WorkspaceLabelListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var labels: [WorkspaceLabelAssignmentSetRequestLabel]
    public var sync: WorkspaceLabelListResponsePayloadSync

    public init(requestId: String, subscriptionId: String? = nil, labels: [WorkspaceLabelAssignmentSetRequestLabel], sync: WorkspaceLabelListResponsePayloadSync) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.labels = labels
        self.sync = sync
    }
}

public struct WorkspaceLabelListResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.list.response"
    public var payload: WorkspaceLabelListResponsePayload

    public init(payload: WorkspaceLabelListResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.update.request"
    public var requestId: String
    public var name: String
    public var newName: String?
    public var color: String?

    public init(requestId: String, name: String, newName: String? = nil, color: String? = nil) {
        self.requestId = requestId
        self.name = name
        self.newName = newName
        self.color = color
    }
}

public struct WorkspaceLabelUpdateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var label: WorkspaceLabelAssignmentSetRequestLabel
    public var affectedWorkspaceCount: Int

    public init(requestId: String, label: WorkspaceLabelAssignmentSetRequestLabel, affectedWorkspaceCount: Int) {
        self.requestId = requestId
        self.label = label
        self.affectedWorkspaceCount = affectedWorkspaceCount
    }
}

public struct WorkspaceLabelUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.update.response"
    public var payload: WorkspaceLabelUpdateResponsePayload

    public init(payload: WorkspaceLabelUpdateResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceLabelUpdatePayloadUpsert: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "upsert"
    public var label: WorkspaceLabelAssignmentSetRequestLabel
    public var previousName: String?
    public var generation: String
    public var seq: Int

    public init(subscriptionId: String? = nil, label: WorkspaceLabelAssignmentSetRequestLabel, previousName: String? = nil, generation: String, seq: Int) {
        self.subscriptionId = subscriptionId
        self.label = label
        self.previousName = previousName
        self.generation = generation
        self.seq = seq
    }
}

public struct WorkspaceLabelUpdatePayloadRemove: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "remove"
    public var name: String
    public var generation: String
    public var seq: Int

    public init(subscriptionId: String? = nil, name: String, generation: String, seq: Int) {
        self.subscriptionId = subscriptionId
        self.name = name
        self.generation = generation
        self.seq = seq
    }
}

public enum WorkspaceLabelUpdatePayload: Codable, Sendable, Equatable {
    case upsert(WorkspaceLabelUpdatePayloadUpsert)
    case remove(WorkspaceLabelUpdatePayloadRemove)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "upsert":
            if let v = try? WorkspaceLabelUpdatePayloadUpsert(from: decoder) { self = .upsert(v) } else { self = .unrecognized(raw) }
        case "remove":
            if let v = try? WorkspaceLabelUpdatePayloadRemove(from: decoder) { self = .remove(v) } else { self = .unrecognized(raw) }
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

public struct WorkspaceLabelUpdate: Codable, Sendable, Equatable {
    public var type: String = "workspace.label.update"
    public var payload: WorkspaceLabelUpdatePayload

    public init(payload: WorkspaceLabelUpdatePayload) {
        self.payload = payload
    }
}

public struct WorkspaceMarkUnreadRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.mark_unread.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceMarkUnreadResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var markedAgentId: String?
    public var success: Bool
    public var error: String?

    public init(requestId: String, workspaceId: String, markedAgentId: String? = nil, success: Bool, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.markedAgentId = markedAgentId
        self.success = success
        self.error = error
    }
}

public struct WorkspaceMarkUnreadResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.mark_unread.response"
    public var payload: WorkspaceMarkUnreadResponsePayload

    public init(payload: WorkspaceMarkUnreadResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceMetadataUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.metadata.update.request"
    public var workspaceId: String
    public var patch: [String: JSONValue]
    public var requestId: String

    public init(workspaceId: String, patch: [String: JSONValue], requestId: String) {
        self.workspaceId = workspaceId
        self.patch = patch
        self.requestId = requestId
    }
}

public struct WorkspaceMetadataUpdateResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var accepted: Bool
    public var metadata: [String: JSONValue]?
    public var error: String?

    public init(requestId: String, workspaceId: String, accepted: Bool, metadata: [String: JSONValue]? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.accepted = accepted
        self.metadata = metadata
        self.error = error
    }
}

public struct WorkspaceMetadataUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.metadata.update.response"
    public var payload: WorkspaceMetadataUpdateResponsePayload

    public init(payload: WorkspaceMetadataUpdateResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspacePinSetRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.pin.set.request"
    public var workspaceId: String
    public var pinned: Bool
    public var requestId: String

    public init(workspaceId: String, pinned: Bool, requestId: String) {
        self.workspaceId = workspaceId
        self.pinned = pinned
        self.requestId = requestId
    }
}

public struct WorkspacePinSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var accepted: Bool
    public var pinnedAt: String?
    public var error: String?

    public init(requestId: String, workspaceId: String, accepted: Bool, pinnedAt: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.accepted = accepted
        self.pinnedAt = pinnedAt
        self.error = error
    }
}

public struct WorkspacePinSetResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.pin.set.response"
    public var payload: WorkspacePinSetResponsePayload

    public init(payload: WorkspacePinSetResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceRecoveryInspectRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.recovery.inspect.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceRecoveryInspectResponsePayloadStateRecoverable: Codable, Sendable, Equatable {
    public var kind: String = "recoverable"
    public var workspaceId: String
    public var workspaceName: String
    public var action: String
    public var branch: String?

    public init(workspaceId: String, workspaceName: String, action: String, branch: String? = nil) {
        self.workspaceId = workspaceId
        self.workspaceName = workspaceName
        self.action = action
        self.branch = branch
    }
}

public struct WorkspaceRecoveryInspectResponsePayloadStateUnavailable: Codable, Sendable, Equatable {
    public var kind: String = "unavailable"
    public var workspaceId: String
    public var reason: String
    public var message: String

    public init(workspaceId: String, reason: String, message: String) {
        self.workspaceId = workspaceId
        self.reason = reason
        self.message = message
    }
}

public enum WorkspaceRecoveryInspectResponsePayloadState: Codable, Sendable, Equatable {
    case recoverable(WorkspaceRecoveryInspectResponsePayloadStateRecoverable)
    case unavailable(WorkspaceRecoveryInspectResponsePayloadStateUnavailable)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "recoverable":
            if let v = try? WorkspaceRecoveryInspectResponsePayloadStateRecoverable(from: decoder) { self = .recoverable(v) } else { self = .unrecognized(raw) }
        case "unavailable":
            if let v = try? WorkspaceRecoveryInspectResponsePayloadStateUnavailable(from: decoder) { self = .unavailable(v) } else { self = .unrecognized(raw) }
        default:
            self = .unrecognized(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .recoverable(let v): try v.encode(to: encoder)
        case .unavailable(let v): try v.encode(to: encoder)
        case .unrecognized(let v): try v.encode(to: encoder)
        }
    }
}

public struct WorkspaceRecoveryInspectResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var state: WorkspaceRecoveryInspectResponsePayloadState

    public init(requestId: String, state: WorkspaceRecoveryInspectResponsePayloadState) {
        self.requestId = requestId
        self.state = state
    }
}

public struct WorkspaceRecoveryInspectResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.recovery.inspect.response"
    public var payload: WorkspaceRecoveryInspectResponsePayload

    public init(payload: WorkspaceRecoveryInspectResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceRecoveryRestoreRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.recovery.restore.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceRecoveryRestoreResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.recovery.restore.response"
    public var payload: WorkspaceArchiveUndoResponsePayload

    public init(payload: WorkspaceArchiveUndoResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceScriptListRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.list.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceScriptListResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var scriptName: String?
    public var script: WorkspaceCreateResponsePayloadCreationWorkspaceScript?
    public var scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]?
    public var error: String?

    public init(requestId: String, workspaceId: String, scriptName: String? = nil, script: WorkspaceCreateResponsePayloadCreationWorkspaceScript? = nil, scripts: [WorkspaceCreateResponsePayloadCreationWorkspaceScript]? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.script = script
        self.scripts = scripts
        self.error = error
    }
}

public struct WorkspaceScriptListResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.list.response"
    public var payload: WorkspaceScriptListResponseMessagePayload

    public init(payload: WorkspaceScriptListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceScriptStartRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.start.request"
    public var workspaceId: String
    public var scriptName: String
    public var requestId: String

    public init(workspaceId: String, scriptName: String, requestId: String) {
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.requestId = requestId
    }
}

public struct WorkspaceScriptStartResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.start.response"
    public var payload: WorkspaceScriptListResponseMessagePayload

    public init(payload: WorkspaceScriptListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceScriptStopRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.stop.request"
    public var workspaceId: String
    public var scriptName: String
    public var requestId: String

    public init(workspaceId: String, scriptName: String, requestId: String) {
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.requestId = requestId
    }
}

public struct WorkspaceScriptStopResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.stop.response"
    public var payload: WorkspaceScriptListResponseMessagePayload

    public init(payload: WorkspaceScriptListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceScriptTunnelCloseRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.tunnel.close.request"
    public var workspaceId: String
    public var scriptName: String
    public var requestId: String

    public init(workspaceId: String, scriptName: String, requestId: String) {
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.requestId = requestId
    }
}

public struct WorkspaceScriptTunnelCloseResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.tunnel.close.response"
    public var payload: WorkspaceScriptListResponseMessagePayload

    public init(payload: WorkspaceScriptListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceScriptTunnelOpenRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.tunnel.open.request"
    public var workspaceId: String
    public var scriptName: String
    public var providerId: String
    public var requestId: String

    public init(workspaceId: String, scriptName: String, providerId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.scriptName = scriptName
        self.providerId = providerId
        self.requestId = requestId
    }
}

public struct WorkspaceScriptTunnelOpenResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.script.tunnel.open.response"
    public var payload: WorkspaceScriptListResponseMessagePayload

    public init(payload: WorkspaceScriptListResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceSetupProgressMessagePayloadBlockedSource: Codable, Sendable, Equatable {
    public var kind: String = "change_request"
    public var forge: String
    public var number: Int
    public var headRepository: String

    public init(forge: String, number: Int, headRepository: String) {
        self.forge = forge
        self.number = number
        self.headRepository = headRepository
    }
}

public struct WorkspaceSetupProgressMessagePayload: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var workspaceId: String
    public var status: String
    public var detail: ToolDetailWorktreeSetup
    public var error: String?
    public var blockedSource: WorkspaceSetupProgressMessagePayloadBlockedSource?

    public init(subscriptionId: String? = nil, workspaceId: String, status: String, detail: ToolDetailWorktreeSetup, error: String? = nil, blockedSource: WorkspaceSetupProgressMessagePayloadBlockedSource? = nil) {
        self.subscriptionId = subscriptionId
        self.workspaceId = workspaceId
        self.status = status
        self.detail = detail
        self.error = error
        self.blockedSource = blockedSource
    }
}

public struct WorkspaceSetupProgressMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace_setup_progress"
    public var payload: WorkspaceSetupProgressMessagePayload

    public init(payload: WorkspaceSetupProgressMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceSetupRunRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.setup.run.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceSetupRunResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var started: Bool
    public var error: String?

    public init(requestId: String, workspaceId: String, started: Bool, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.started = started
        self.error = error
    }
}

public struct WorkspaceSetupRunResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace.setup.run.response"
    public var payload: WorkspaceSetupRunResponseMessagePayload

    public init(payload: WorkspaceSetupRunResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceSetupSnapshot: Codable, Sendable, Equatable {
    public var status: String
    public var detail: ToolDetailWorktreeSetup
    public var error: String?
    public var blockedSource: WorkspaceSetupProgressMessagePayloadBlockedSource?

    public init(status: String, detail: ToolDetailWorktreeSetup, error: String? = nil, blockedSource: WorkspaceSetupProgressMessagePayloadBlockedSource? = nil) {
        self.status = status
        self.detail = detail
        self.error = error
        self.blockedSource = blockedSource
    }
}

public struct WorkspaceSetupStatusRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace_setup_status_request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceSetupStatusResponseMessagePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var snapshot: WorkspaceSetupSnapshot?

    public init(requestId: String, workspaceId: String, snapshot: WorkspaceSetupSnapshot? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.snapshot = snapshot
    }
}

public struct WorkspaceSetupStatusResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace_setup_status_response"
    public var payload: WorkspaceSetupStatusResponseMessagePayload

    public init(payload: WorkspaceSetupStatusResponseMessagePayload) {
        self.payload = payload
    }
}

public struct WorkspaceSetupSubscribeRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.setup.subscribe.request"
    public var workspaceId: String
    public var requestId: String

    public init(workspaceId: String, requestId: String) {
        self.workspaceId = workspaceId
        self.requestId = requestId
    }
}

public struct WorkspaceSetupSubscribeResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var subscriptionId: String?
    public var workspaceId: String
    public var snapshot: WorkspaceSetupSnapshot?

    public init(requestId: String, subscriptionId: String? = nil, workspaceId: String, snapshot: WorkspaceSetupSnapshot? = nil) {
        self.requestId = requestId
        self.subscriptionId = subscriptionId
        self.workspaceId = workspaceId
        self.snapshot = snapshot
    }
}

public struct WorkspaceSetupSubscribeResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.setup.subscribe.response"
    public var payload: WorkspaceSetupSubscribeResponsePayload

    public init(payload: WorkspaceSetupSubscribeResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceTitleSetRequest: Codable, Sendable, Equatable {
    public var type: String = "workspace.title.set.request"
    public var workspaceId: String
    public var title: String?
    public var requestId: String

    public init(workspaceId: String, title: String? = nil, requestId: String) {
        self.workspaceId = workspaceId
        self.title = title
        self.requestId = requestId
    }
}

public struct WorkspaceTitleSetResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var workspaceId: String
    public var accepted: Bool
    public var title: String?
    public var error: String?

    public init(requestId: String, workspaceId: String, accepted: Bool, title: String? = nil, error: String? = nil) {
        self.requestId = requestId
        self.workspaceId = workspaceId
        self.accepted = accepted
        self.title = title
        self.error = error
    }
}

public struct WorkspaceTitleSetResponse: Codable, Sendable, Equatable {
    public var type: String = "workspace.title.set.response"
    public var payload: WorkspaceTitleSetResponsePayload

    public init(payload: WorkspaceTitleSetResponsePayload) {
        self.payload = payload
    }
}

public struct WorkspaceUpdateMessagePayloadUpsert: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "upsert"
    public var workspace: WorkspaceCreateResponsePayloadCreationWorkspace
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, workspace: WorkspaceCreateResponsePayloadCreationWorkspace, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.workspace = workspace
        self.generation = generation
        self.seq = seq
    }
}

public struct WorkspaceUpdateMessagePayloadRemove: Codable, Sendable, Equatable {
    public var subscriptionId: String?
    public var kind: String = "remove"
    public var id: String
    public var emptyProject: FetchWorkspacesResponseMessagePayloadEmptyProject?
    public var removedProjectId: String?
    public var generation: String?
    public var seq: Int?

    public init(subscriptionId: String? = nil, id: String, emptyProject: FetchWorkspacesResponseMessagePayloadEmptyProject? = nil, removedProjectId: String? = nil, generation: String? = nil, seq: Int? = nil) {
        self.subscriptionId = subscriptionId
        self.id = id
        self.emptyProject = emptyProject
        self.removedProjectId = removedProjectId
        self.generation = generation
        self.seq = seq
    }
}

public enum WorkspaceUpdateMessagePayload: Codable, Sendable, Equatable {
    case upsert(WorkspaceUpdateMessagePayloadUpsert)
    case remove(WorkspaceUpdateMessagePayloadRemove)
    case unrecognized(JSONValue)

    public static let discriminator = "kind"

    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        switch raw["kind"]?.stringValue {
        case "upsert":
            if let v = try? WorkspaceUpdateMessagePayloadUpsert(from: decoder) { self = .upsert(v) } else { self = .unrecognized(raw) }
        case "remove":
            if let v = try? WorkspaceUpdateMessagePayloadRemove(from: decoder) { self = .remove(v) } else { self = .unrecognized(raw) }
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

public struct WorkspaceUpdateMessage: Codable, Sendable, Equatable {
    public var type: String = "workspace_update"
    public var payload: WorkspaceUpdateMessagePayload

    public init(payload: WorkspaceUpdateMessagePayload) {
        self.payload = payload
    }
}

public struct WriteProjectConfigRequestMessageExpectedRevision: Codable, Sendable, Equatable {
    public var mtimeMs: Double
    public var size: Double

    public init(mtimeMs: Double, size: Double) {
        self.mtimeMs = mtimeMs
        self.size = size
    }
}

public struct WriteProjectConfigRequestMessage: Codable, Sendable, Equatable {
    public var type: String = "write_project_config_request"
    public var requestId: String
    public var repoRoot: String
    public var config: PaseoConfigRaw
    public var expectedRevision: WriteProjectConfigRequestMessageExpectedRevision?

    public init(requestId: String, repoRoot: String, config: PaseoConfigRaw, expectedRevision: WriteProjectConfigRequestMessageExpectedRevision? = nil) {
        self.requestId = requestId
        self.repoRoot = repoRoot
        self.config = config
        self.expectedRevision = expectedRevision
    }
}

public struct WriteProjectConfigResponseMessage: Codable, Sendable, Equatable {
    public var type: String = "write_project_config_response"
    public var payload: JSONValue

    public init(payload: JSONValue) {
        self.payload = payload
    }
}

public struct ScheduleInspectRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/inspect"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct ScheduleInspectResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/inspect/response"
    public var payload: ScheduleRunOnceResponsePayload

    public init(payload: ScheduleRunOnceResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleLogsRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/logs"
    public var requestId: String
    public var scheduleId: String

    public init(requestId: String, scheduleId: String) {
        self.requestId = requestId
        self.scheduleId = scheduleId
    }
}

public struct ScheduleLogsResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var runs: [ScheduleRunOnceResponsePayloadScheduleRun]
    public var error: String?

    public init(requestId: String, runs: [ScheduleRunOnceResponsePayloadScheduleRun], error: String? = nil) {
        self.requestId = requestId
        self.runs = runs
        self.error = error
    }
}

public struct ScheduleLogsResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/logs/response"
    public var payload: ScheduleLogsResponsePayload

    public init(payload: ScheduleLogsResponsePayload) {
        self.payload = payload
    }
}

public struct ScheduleUpdateRequestNewAgentConfig: Codable, Sendable, Equatable {
    public var provider: String?
    public var model: String?
    public var modeId: String?
    public var thinkingOptionId: String?
    public var archiveOnFinish: Bool?
    public var isolation: String?
    public var cwd: String?

    public init(provider: String? = nil, model: String? = nil, modeId: String? = nil, thinkingOptionId: String? = nil, archiveOnFinish: Bool? = nil, isolation: String? = nil, cwd: String? = nil) {
        self.provider = provider
        self.model = model
        self.modeId = modeId
        self.thinkingOptionId = thinkingOptionId
        self.archiveOnFinish = archiveOnFinish
        self.isolation = isolation
        self.cwd = cwd
    }
}

public struct ScheduleUpdateRequest: Codable, Sendable, Equatable {
    public var type: String = "schedule/update"
    public var requestId: String
    public var scheduleId: String
    public var name: String?
    public var prompt: String?
    public var cadence: ScheduleCreateRequestCadence?
    public var newAgentConfig: ScheduleUpdateRequestNewAgentConfig?
    public var maxRuns: Int?
    public var expiresAt: String?

    public init(requestId: String, scheduleId: String, name: String? = nil, prompt: String? = nil, cadence: ScheduleCreateRequestCadence? = nil, newAgentConfig: ScheduleUpdateRequestNewAgentConfig? = nil, maxRuns: Int? = nil, expiresAt: String? = nil) {
        self.requestId = requestId
        self.scheduleId = scheduleId
        self.name = name
        self.prompt = prompt
        self.cadence = cadence
        self.newAgentConfig = newAgentConfig
        self.maxRuns = maxRuns
        self.expiresAt = expiresAt
    }
}

public struct ScheduleUpdateResponse: Codable, Sendable, Equatable {
    public var type: String = "schedule/update/response"
    public var payload: ScheduleRunOnceResponsePayload

    public init(payload: ScheduleRunOnceResponsePayload) {
        self.payload = payload
    }
}

public struct LocalSpeechModel: Codable, Sendable, Equatable {
    public var id: String
    public var kind: String
    public var label: String
    public var description: String
    public var languages: [String]
    public var downloadSizeBytes: Double
    public var isDefault: Bool
    public var inUse: Bool
    public var status: String
    public var receivedBytes: Double?
    public var totalBytes: Double?
    public var error: String?

    public init(id: String, kind: String, label: String, description: String, languages: [String], downloadSizeBytes: Double, isDefault: Bool, inUse: Bool, status: String, receivedBytes: Double? = nil, totalBytes: Double? = nil, error: String? = nil) {
        self.id = id
        self.kind = kind
        self.label = label
        self.description = description
        self.languages = languages
        self.downloadSizeBytes = downloadSizeBytes
        self.isDefault = isDefault
        self.inUse = inUse
        self.status = status
        self.receivedBytes = receivedBytes
        self.totalBytes = totalBytes
        self.error = error
    }
}

public struct SpeechLocalModelsDeleteRequest: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.delete.request"
    public var requestId: String
    public var modelId: String

    public init(requestId: String, modelId: String) {
        self.requestId = requestId
        self.modelId = modelId
    }
}

public struct SpeechLocalModelsDeleteResponse: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.delete.response"
    public var payload: LegacyOpenInEditorResponseMessagePayload

    public init(payload: LegacyOpenInEditorResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SpeechLocalModelsDownloadRequest: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.download.request"
    public var requestId: String
    public var modelId: String

    public init(requestId: String, modelId: String) {
        self.requestId = requestId
        self.modelId = modelId
    }
}

public struct SpeechLocalModelsDownloadResponse: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.download.response"
    public var payload: LegacyOpenInEditorResponseMessagePayload

    public init(payload: LegacyOpenInEditorResponseMessagePayload) {
        self.payload = payload
    }
}

public struct SpeechLocalModelsListRequest: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.list.request"
    public var requestId: String

    public init(requestId: String) {
        self.requestId = requestId
    }
}

public struct SpeechLocalModelsListResponsePayload: Codable, Sendable, Equatable {
    public var requestId: String
    public var models: [LocalSpeechModel]
    public var error: String?

    public init(requestId: String, models: [LocalSpeechModel], error: String? = nil) {
        self.requestId = requestId
        self.models = models
        self.error = error
    }
}

public struct SpeechLocalModelsListResponse: Codable, Sendable, Equatable {
    public var type: String = "speech.local_models.list.response"
    public var payload: SpeechLocalModelsListResponsePayload

    public init(payload: SpeechLocalModelsListResponsePayload) {
        self.payload = payload
    }
}

public typealias ActiveTurnBehavior = String
public typealias ActivityLogPayload = ActivityLogMessagePayload
public typealias AgentActiveTurnBehavior = String
public typealias AgentAttachment = WorkspaceCreateRequestAgentAttachment
public typealias AgentBackgroundWorkSummary = AgentSnapshotBackgroundWork
public typealias AgentConfigApply = AgentConfigApplyRequestMessageConfig
public typealias AgentFeature = AgentSnapshotFeature
public typealias AgentFeatureSelect = AgentSnapshotFeatureSelect
public typealias AgentFeatureToggle = AgentSnapshotFeatureToggle
public typealias AgentMetric = AgentSnapshotSessionMetric
public typealias AgentOptionChoice = AgentSnapshotControlSelectChoice
public typealias AgentOptionControl = AgentSnapshotControl
public typealias AgentOptionSelectControl = AgentSnapshotControlSelect
public typealias AgentOptionToggleControl = AgentSnapshotControlToggle
public typealias AgentPermissionRequestPayload = PermissionRequest
public typealias AgentPermissionResponse = PermissionResolution
public typealias AgentQueueMissReason = String
public typealias AgentRewindMode = String
public typealias AgentSearchMatchField = String
public typealias AgentSearchMatch = AgentEntrySearchMatche
public typealias AgentStatus = String
public typealias AgentStreamEventPayload = StreamEvent
public typealias AgentTimelineCursor = FetchAgentTimelineRequestMessageCursor
public typealias AgentTimelineEntryPayload = TimelineEntry
public typealias AgentTimelineItemPayload = TimelineItem
public typealias AgentTimelineRetirement = FetchAgentTimelineResponseMessagePayloadRetirement
public typealias ChangeRequestCheckoutSource = CreateAgentRequestMessageGitCheckoutSource
public typealias CheckoutGithubCheckDetails = CheckoutCheckDetails
public typealias CheckoutPrStatus = CheckoutPrStatusResponsePayloadStatus
public typealias CompactProviderSnapshotEntry = GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntry
public typealias CompactProviderSnapshotModel = GetProvidersSnapshotResponseMessagePayloadCompactSnapshotEntryModel
public typealias CompactProviderSnapshot = GetProvidersSnapshotResponseMessagePayloadCompactSnapshot
public typealias CreateAgentWorktreeTarget = CreateAgentRequestMessageWorktree
public typealias CreationSnapshot = WorkspaceCreateResponsePayloadCreation
public typealias DaemonPermission = String
public typealias DaemonSessionIpSource = String
public typealias DaemonSessionSummary = DaemonClientsChangedPayloadSession
public typealias DaemonSessionTransport = String
public typealias DirectoryPluginSource = DaemonConfigChangedStatusPayloadConfigPluginsValue
public typealias ExternalResourceAttachmentMetadata = AgentForkContextResponseMessagePayloadAttachmentExternalResource
public typealias FileVersion = FileSubscribeResponsePayloadInitial
public typealias FileWriteResult = FileWriteResponsePayloadResult
public typealias FirstAgentContext = WorkspaceCreateRequestFirstAgentContext
public typealias ForgeAuthState = JSONValue
public typealias ForgeChangeRequestAttachment = WorkspaceCreateRequestAgentAttachmentForgeChangeRequest
public typealias ForgeIssueAttachment = WorkspaceCreateRequestAgentAttachmentForgeIssue
public typealias ForgeSearchKind = String
public typealias ForgeWeb = WorkspaceCreateResponsePayloadCreationWorkspaceForgeWeb
public typealias GitHubIssueAttachment = WorkspaceCreateRequestAgentAttachmentGithubIssue
public typealias GitHubPrAttachment = WorkspaceCreateRequestAgentAttachmentGithubPr
public typealias GitHubSearchKind = String
public typealias HelloClientInfo = WSHelloMessageClientInfo
public typealias HelloClientPlatform = String
public typealias HexColor = String
public typealias HubExecutionAgentValidationIssue = HubExecutionAgentValidateResponsePayloadIssue
public typealias HubExecutionControlAction = String
public typealias HubRelationshipStatus = HubManagementDaemonConnectResponsePayloadStatus
public typealias McpServerApproval = McpServerAccessChangedPayloadApproval
public typealias McpServerAuthKind = String
public typealias McpServerCredential = McpServerAccessChangedPayloadCredential
public typealias McpServerStatus = McpServerConfigureResponsePayloadStatus
public typealias McpServerTunnelStatus = McpServerConfigureResponsePayloadStatusTunnel
public typealias MutableDaemonConfig = DaemonConfigChangedStatusPayloadConfig
public typealias MutableDaemonToolGroups = DaemonConfigChangedStatusPayloadConfigToolsGroups
public typealias MutableDaemonToolsConfigPatch = MutableDaemonConfigPatchTools
public typealias MutableDaemonToolsConfig = DaemonConfigChangedStatusPayloadConfigTools
public typealias PaseoLifecycleCommandRaw = JSONValue
public typealias PaseoMetadataGenerationEntry = PaseoConfigRawMetadataGenerationTitle
public typealias PaseoMetadataGeneration = PaseoConfigRawMetadataGeneration
public typealias PaseoScriptEntryRaw = PaseoConfigRawScriptsValue
public typealias PaseoWorktreeConfigRaw = PaseoConfigRawWorktree
public typealias PluginCatalogChangedStatusPayload = KnownStatusPayloadPluginCatalogChanged
public typealias PluginId = String
public typealias PluginInstallation = PluginDirectoryInstallResponsePayloadPluginInstallation
public typealias PluginListItem = PluginDirectoryInstallResponsePayloadPlugin
public typealias PluginNotificationOpenTarget = JSONValue
public typealias PluginNpmInstallation = PluginDirectoryInstallResponsePayloadPluginNpm
public typealias PluginRequirements = PluginCatalogGetResponsePayloadPluginRequirements
public typealias PluginSettingsChangedStatusPayload = KnownStatusPayloadPluginSettingsChanged
public typealias PluginSourceIdentity = PluginDirectoryInstallResponsePayloadPluginInstallationIdentity
public typealias PluginSource = DaemonConfigChangedStatusPayloadConfigPluginsValue
public typealias PluginStatus = String
public typealias PluginUpdatePreview = PluginUpdatePreviewResponsePayloadPlugin
public typealias PluginUpdateProposal = PluginUpdateApplyRequestProposal
public typealias PluginUpdateResult = PluginUpdateApplyResponsePayloadPlugin
public typealias PluginUpdateSelection = PluginUpdatePreviewRequestTarget
public typealias PluginUpdateTarget = PluginUpdateApplyRequestProposalTarget
public typealias ProjectCheckoutLitePayload = JSONValue
public typealias ProjectCreateDirectoryErrorCode = String
public typealias ProjectGithubCloneProtocol = String
public typealias ProjectIconSource = ProjectIconSetRequestSource
public typealias ProjectPlacementPayload = AgentEntryProject
public typealias ProviderInstallationInspection = ProviderInstallationInspectResponseMessagePayloadInstallationInspection
public typealias ProviderInstallation = ProviderInstallationInspectResponseMessagePayloadInstallation
public typealias ProviderInstallationUpdateCheck = ProviderInstallationCheckUpdatesResponseMessagePayloadUpdateCheck
public typealias ProviderInstallationUpdate = ProviderInstallationUpdateResponseMessagePayloadUpdate
public typealias ProviderSnapshotEntry = GetProvidersSnapshotResponseMessagePayloadEntry
public typealias ProviderSnapshotThinkingSet = GetProvidersSnapshotResponseMessagePayloadCompactSnapshotThinkingSet
public typealias ProviderUsage = ProviderUsageListResponseMessagePayloadProvider
public typealias ProviderUsageStatus = String
public typealias ProviderUsageTone = String
public typealias ProviderUsageWindow = ProviderUsageListResponseMessagePayloadProviderWindow
public typealias QueuedAgentMessagePayload = AgentQueueSyncResponseMessagePayloadSnapshotItemValue
public typealias QueuedMessageSender = AgentQueueSyncResponseMessagePayloadSnapshotItemValueSender
public typealias QueuedProviderSwitch = AgentQueueSyncResponseMessagePayloadSnapshotItemValueProviderSwitch
public typealias RecentProviderSessionDescriptorPayload = FetchRecentProviderSessionsResponseMessagePayloadEntry
public typealias RestartRequestedStatusPayload = KnownStatusPayloadRestartRequested
public typealias ReviewAttachmentComment = WorkspaceCreateRequestAgentAttachmentReviewComment
public typealias ReviewAttachmentContextLine = WorkspaceCreateRequestAgentAttachmentReviewCommentContextTargetLine
public typealias ReviewAttachment = WorkspaceCreateRequestAgentAttachmentReview
public typealias ServerCapabilityState = ServerCapabilitiesVoiceDictation
public typealias ServerVoiceCapabilities = ServerCapabilitiesVoice
public typealias SessionEventSubscription = String
public typealias ShutdownRequestedStatusPayload = KnownStatusPayloadShutdownRequested
public typealias TerminalCursorStyle = String
public typealias TerminalDefaultColors = CreateTerminalRequestDefaultColors
public typealias TerminalProfile = DaemonConfigChangedStatusPayloadConfigTerminalProfile
public typealias TextAttachment = AgentForkContextResponseMessagePayloadAttachment
public typealias TimelineFreshness = String
public typealias TunnelExposure = TunnelExposureChangedPayloadExposure
public typealias TunnelExposureState = String
public typealias TunnelExposureTarget = TunnelExposureChangedPayloadExposureTarget
public typealias TunnelStability = String
public typealias UploadedFileAttachment = WorkspaceCreateRequestAgentAttachmentUploadedFile
public typealias UploadedImage = TimelineItemUserMessageImage
public typealias UsageProblem = UsageListReportsUpdateMessagePayloadReportReportUnavailableProblem
public typealias UsageRefresh = String
public typealias UsageReportEntry = UsageListReportsUpdateMessagePayloadReport
public typealias WSClientType = String
public typealias WSTunnelReadyMessage = WSTunnelHandshakeResponseTunnelReady
public typealias WorkspaceArchiveWarning = PaseoWorktreeArchiveResponsePayloadWarning
public typealias WorkspaceDescriptorPayload = WorkspaceCreateResponsePayloadCreationWorkspace
public typealias WorkspaceGitHubRuntimePayload = WorkspaceCreateResponsePayloadCreationWorkspaceGithubRuntime
public typealias WorkspaceInitialAgent = WorkspaceCreateRequestAgent
public typealias WorkspaceLabelColor = String
public typealias WorkspaceLabelDefinition = WorkspaceLabelAssignmentSetRequestLabel
public typealias WorkspaceProjectDescriptorPayload = FetchWorkspacesResponseMessagePayloadEmptyProject
public typealias WorkspaceRecoveryState = WorkspaceRecoveryInspectResponsePayloadState
public typealias WorkspaceScriptHealth = String
public typealias WorkspaceScriptLifecycle = String
public typealias WorkspaceScriptPayload = WorkspaceCreateResponsePayloadCreationWorkspaceScript
public typealias WorkspaceScriptTunnel = WorkspaceCreateResponsePayloadCreationWorkspaceScriptTunnel
public typealias SpeechSettingsPatch = MutableDaemonConfigPatchFeatures
public typealias SpeechSettings = DaemonConfigChangedStatusPayloadConfigFeatures
public typealias SpeechSttSettings = JSONValue
public typealias SpeechTtsSettings = JSONValue
